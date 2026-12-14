"use strict";

const { initializeApp } = require("firebase-admin/app");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { logger } = require("firebase-functions");
const { defineSecret } = require("firebase-functions/params");

const { sendMessage, SCAN_MODEL, NOTES_MODEL, ALLOWED_MODELS } = require("./src/anthropic");
const boardPrompt = require("./src/boardPrompt");
const notesPrompt = require("./src/notesPrompt");
const refinePrompt = require("./src/refinePrompt");
const { guardedProposal } = require("./src/refineGuard");
const { refineSchema } = require("./src/refineSchema");
const { boardSchema } = require("./src/boardSchema");
const { boardForForm, withHeavySingleAsLoad, withLadderInItsField, withLineCountsOutOfLadder, withLoadsOutOfReps, withSideBlocksComplete } = require("./src/boardCompat");
const { notesSchema, BOUNDS } = require("./src/notesSchema");
const quota = require("./src/quota");
const stats = require("./src/stats");
const { deleteAccountData } = require("./src/account");
const { sideRequestsOf, withBuiltSides } = require("./src/sideBuilder");

initializeApp();

// Only the name lives in the repository. The value is uploaded per project with
// `firebase functions:secrets:set ANTHROPIC_API_KEY` and mounted at deploy time.
const anthropicKey = defineSecret("ANTHROPIC_API_KEY");

const options = {
  region: "europe-central2",
  secrets: [anthropicKey],
  timeoutSeconds: 120,
  memory: "512MiB",
  // The scan photo travels inline; a downscaled board sits far below this.
  enforceAppCheck: false,
};

// No secret is mounted: erasing an account never reaches the model.
const accountOptions = {
  region: "europe-central2",
  timeoutSeconds: 120,
  memory: "256MiB",
  enforceAppCheck: false,
};

const MAX_IMAGE_BASE64 = 6_000_000;
const MAX_OCR_CHARS = 20_000;
const MAX_LANGUAGE_CHARS = 40;
const MAX_WORKOUTS = 20;
const MAX_EXERCISES = 60;
const MAX_NAME_CHARS = 120;
const MAX_BOARD_CHARS = 100_000;
const MAX_MESSAGE_CHARS = 1_000;
const MAX_REFINE_TURNS = 12;
const MAX_REFINE_USER_MESSAGES = 6;
const MAX_FINDINGS = 30;
const MAX_FINDING_CHARS = 300;

/** Reads a board photo into the `ScannedBoard` JSON the app already decodes. */
exports.scanBoard = onCall(options, async (request) => {
  const uid = requireUid(request);
  const { mode, image, ocrText, language, model, formVersion } = parseScanInput(request.data ?? {});

  const now = new Date();
  const taken = await reserve(uid, "scan", now);
  try {
    const content =
      mode === "text"
        ? [{ type: "text", text: boardPrompt.textUserPrompt(ocrText, language) }]
        : [
            { type: "image", source: { type: "base64", media_type: "image/jpeg", data: image } },
            { type: "text", text: boardPrompt.visionUserPrompt(mode === "visionWithHint" ? ocrText : null, language) },
          ];

    const { text, usage } = await sendMessage({
      apiKey: anthropicKey.value(),
      model,
      system: boardPrompt.systemPrompt,
      content,
      // Writing the cache costs 25% more and nothing reads it below ~70 scans a day.
      cacheSystem: false,
      effort: "low",
      schema: boardSchema,
    });

    const parsed = JSON.parse(text);
    const board = boardForForm(withSideBlocksComplete(withLadderInItsField(withLineCountsOutOfLadder(withHeavySingleAsLoad(withLoadsOutOfReps(parsed))))), formVersion);
    logScanTranscript(parsed);
    await stats.recordCall(uid, "scan", usage, now);
    return { board, quota: taken };
  } catch (error) {
    await quota.release(uid, "scan", now);
    throw asHttpsError(error);
  }
});

/** Writes the warm-up or cool-down cue for a planned session. */
exports.trainingNote = onCall(options, async (request) => {
  const uid = requireUid(request);
  const { kind, workouts, durationMinutes, sideBlock, sideBlockFirst, language } = parseNoteInput(request.data ?? {});

  const now = new Date();
  const taken = await reserve(uid, "note", now);
  try {
    const { text, usage } = await sendMessage({
      apiKey: anthropicKey.value(),
      model: NOTES_MODEL,
      system: notesPrompt.systemPrompt(kind, language),
      content: [{ type: "text", text: notesPrompt.userPrompt(kind, workouts, durationMinutes, sideBlock, sideBlockFirst) }],
      cacheSystem: false,
      effort: "medium",
      // No length from the caller means the model picks one, and a schema is the
      // only way it can report a number next to the prose.
      schema: durationMinutes === null ? notesSchema(kind) : null,
    });

    const cues = notes(kind, text, durationMinutes);
    await stats.recordCall(uid, "note", usage, now);
    return { ...cues, quota: taken };
  } catch (error) {
    await quota.release(uid, "note", now);
    throw asHttpsError(error);
  }
});

/** Corrects a scanned board through a short chat; a board comes back only after the athlete confirmed. */
exports.refinePlan = onCall(options, async (request) => {
  const uid = requireUid(request);
  const input = parseRefineInput(request.data ?? {});

  const now = new Date();
  const taken = await reserve(uid, "refine", now);
  try {
    const { text, usage } = await sendMessage({
      apiKey: anthropicKey.value(),
      model: SCAN_MODEL,
      system: refinePrompt.systemPrompt,
      content: [{ type: "text", text: refinePrompt.userPrompt(input) }],
      // A chat sends its turns minutes apart, so the board rules are read back from the cache.
      cacheSystem: true,
      effort: "low",
      schema: refineSchema,
    });

    const reply = JSON.parse(text);
    let proposed = Array.isArray(reply.proposal) ? reply.proposal[0] : undefined;
    let spent = usage;
    let changes = Array.isArray(reply.changes) ? reply.changes.filter((change) => typeof change === "string") : [];
    // Without a board, only the yes turn may start a build; a restatement can carry requests too early.
    let requests = proposed || reply.confirmed === true ? sideRequestsOf(reply) : [];
    // A warm-up or cool-down alone comes without a board: the chat copying it is where blocks got lost.
    if (!proposed && requests.length > 0) proposed = input.board;
    const proposedByChat = Boolean(proposed);
    ({ proposed, requests } = guardedProposal({ before: input.board, proposed, requests, changes }));
    if (!proposed) changes = [];
    // The chat's own words may claim a change the guard found empty; the athlete gets a plain line instead.
    const replyText = proposedByChat && !proposed ? nothingChangedReply(input.language) : asString(reply.reply, "");
    if (requests.length > 0) {
      const built = await withBuiltSides({
        apiKey: anthropicKey.value(),
        board: proposed,
        requests,
        language: input.language,
        previousBoard: input.board,
      });
      // The chat restates the warm-up in its own changes against its rules; when it touched no
      // workout block, its lines can only be about the sides, and the builder's lines say it right.
      const ownChanges = workoutBlocksChanged(input.board, proposed) ? changes : [];
      proposed = built.board;
      changes = [...ownChanges, ...built.changes];
      // One chat reply on the sheet, the builder's tokens included.
      spent = built.usages.reduce(
        (total, side) => ({ inputTokens: total.inputTokens + side.inputTokens, outputTokens: total.outputTokens + side.outputTokens }),
        spent
      );
    }
    const board = proposed ? boardForForm(withSideBlocksComplete(withLadderInItsField(withLineCountsOutOfLadder(withHeavySingleAsLoad(withLoadsOutOfReps(proposed))))), input.formVersion) : null;
    logRefineTranscript(input, reply, proposed, requests);
    await stats.recordCall(uid, "refine", spent, now);
    return {
      reply: replyText,
      board,
      changes: board ? changes : [],
      quota: taken,
    };
  } catch (error) {
    await quota.release(uid, "refine", now);
    throw asHttpsError(error);
  }
});

/** Said when a proposal changed nothing, in the app's languages; English for any other. */
function nothingChangedReply(language) {
  const lines = {
    Polish: "Ta zmiana nic nie zmieniła w planie. Napisz dokładniej, co mam poprawić.",
    German: "Diese Änderung hat am Plan nichts geändert. Schreib genauer, was ich korrigieren soll.",
    Spanish: "Este cambio no modificó nada del plan. Dime con más detalle qué debo corregir.",
    French: "Ce changement n’a rien modifié dans le plan. Dis-moi plus précisément ce que je dois corriger.",
    Italian: "Questa modifica non ha cambiato nulla nel piano. Dimmi con più precisione cosa correggere.",
  };
  return lines[language] ?? "That change left the plan as it was. Tell me more precisely what to correct.";
}

/** The value as JSON with object keys sorted, so two boards compare by content, not key order. */
const canonical = (value) =>
  Array.isArray(value)
    ? `[${value.map(canonical).join(",")}]`
    : value !== null && typeof value === "object"
      ? `{${Object.keys(value).sort().map((key) => `${JSON.stringify(key)}:${canonical(value[key])}`).join(",")}}`
      : JSON.stringify(value);

/** Whether any section other than a warm-up or cool-down differs between the two boards. */
function workoutBlocksChanged(before, after) {
  const workouts = (board) =>
    canonical((Array.isArray(board?.sections) ? board.sections : []).filter((section) => section?.kind !== "warmup" && section?.kind !== "cooldown"));
  return workouts(before) !== workouts(after);
}

/**
 * Writes what the model read off the board and the board it built, so a wrong scan can be traced.
 *
 * Only where `LOG_SCAN_CONTENT` is set, which lives in the development environment file alone.
 * The photo itself is never logged, nor any account id.
 */
function logScanTranscript(board) {
  if (process.env.LOG_SCAN_CONTENT !== "true") return;
  logger.info("scan transcript", { reading: board.reading, board });
}

/**
 * Writes the whole chat turn to the log, so a wrong correction can be traced in development.
 *
 * Only where `LOG_REFINE_CONTENT` is set, which lives in the development environment file alone:
 * production never logs what athletes write. No account id is logged.
 */
function logRefineTranscript(input, reply, proposed, sideRequests) {
  if (process.env.LOG_REFINE_CONTENT !== "true") return;
  logger.info("refine transcript", {
    messages: input.messages,
    findings: input.findings,
    reply: reply.reply,
    changes: reply.changes,
    sideRequests,
    boardBefore: input.board,
    boardAfter: proposed ?? null,
  });
}

/** Erases everything stored under the caller's account, then the account itself. */
exports.deleteMyData = onCall(accountOptions, async (request) => {
  const uid = requireUid(request);
  try {
    return await deleteAccountData(uid);
  } catch (error) {
    logger.error("account deletion failed", { message: error.message });
    throw asHttpsError(error);
  }
});

// MARK: - Allowance

/** Takes one unit of today's allowance; a call turned away by it is counted on the way out. */
async function reserve(uid, feature, now) {
  try {
    return await quota.reserve(uid, feature, now);
  } catch (error) {
    if (error instanceof HttpsError && error.message === "daily-limit-reached") await stats.recordLimitHit(feature, now);
    throw error;
  }
}

// MARK: - Input

function requireUid(request) {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "sign-in-required");
  return uid;
}

function parseScanInput(data) {
  const mode = data.mode;
  if (!["vision", "visionWithHint", "text"].includes(mode)) {
    throw new HttpsError("invalid-argument", "unknown-mode");
  }

  const ocrText = clamp(asString(data.ocrText, ""), MAX_OCR_CHARS);
  const language = clamp(asString(data.language, "English"), MAX_LANGUAGE_CHARS);
  const image = asString(data.image, "");

  if (mode === "text") {
    if (ocrText.trim().length === 0) throw new HttpsError("invalid-argument", "missing-text");
  } else {
    if (image.length === 0) throw new HttpsError("invalid-argument", "missing-image");
    if (image.length > MAX_IMAGE_BASE64) throw new HttpsError("invalid-argument", "image-too-large");
  }

  // A build that names no form predates the field, so it reads the first one.
  const formVersion = Number.isInteger(data.formVersion) && data.formVersion > 0 ? data.formVersion : 1;

  return { mode, image, ocrText, language, model: scanModel(data.model), formVersion };
}

/**
 * The model this scan runs on.
 *
 * A caller may name one only where `ALLOW_MODEL_OVERRIDE` is set, which lives in
 * the development environment file alone — production ignores the field however
 * the request was built, so comparing models never becomes a user-facing switch.
 */
function scanModel(requested) {
  if (process.env.ALLOW_MODEL_OVERRIDE !== "true") return SCAN_MODEL;
  return ALLOWED_MODELS.has(requested) ? requested : SCAN_MODEL;
}

/**
 * Every cue in the reply, whichever was asked for.
 *
 * One shape for every kind so the phone decodes a single type; anything not
 * requested is null rather than absent. A length comes back only when the model
 * chose it — one the caller set is already theirs.
 */
function notes(kind, text, durationMinutes) {
  if (durationMinutes !== null) {
    return kind === "warmUp"
      ? { warmUp: text, warmUpMinutes: null, coolDown: null, coolDownMinutes: null }
      : { warmUp: null, warmUpMinutes: null, coolDown: text, coolDownMinutes: null };
  }
  const parsed = JSON.parse(text);
  return {
    warmUp: parsed.warmUp ?? null,
    warmUpMinutes: clampMinutes(parsed.warmUpMinutes, BOUNDS.warmUp),
    coolDown: parsed.coolDown ?? null,
    coolDownMinutes: clampMinutes(parsed.coolDownMinutes, BOUNDS.coolDown),
  };
}

/** The model's own number, held to the range the prompt asked for. */
function clampMinutes(value, bounds) {
  if (!Number.isFinite(value)) return null;
  return Math.min(bounds.max, Math.max(bounds.min, Math.round(value)));
}

function parseNoteInput(data) {
  const kind = data.kind;
  if (!["warmUp", "coolDown", "both"].includes(kind)) {
    throw new HttpsError("invalid-argument", "unknown-kind");
  }

  const rawWorkouts = Array.isArray(data.workouts) ? data.workouts.slice(0, MAX_WORKOUTS) : [];
  if (rawWorkouts.length === 0) throw new HttpsError("invalid-argument", "missing-workouts");

  const workouts = rawWorkouts.map(noteWorkout);

  // The warm-up's or cool-down's own block (an activation, a finisher): only a single cue can sit around it.
  const hasSideBlock =
    kind !== "both" && data.sideBlock && typeof data.sideBlock === "object" && !Array.isArray(data.sideBlock);
  const sideBlock = hasSideBlock ? noteWorkout(data.sideBlock) : null;
  const sideBlockFirst = sideBlock !== null && data.sideBlockFirst === true;

  // Asked for both cues, the model decides each length: one number cannot serve two.
  const duration = Number(data.durationMinutes);
  const durationMinutes =
    kind !== "both" && Number.isFinite(duration) && duration > 0 ? Math.round(duration) : null;

  return {
    kind,
    workouts,
    durationMinutes,
    sideBlock,
    sideBlockFirst,
    language: clamp(asString(data.language, "English"), MAX_LANGUAGE_CHARS),
  };
}

/** One workout reduced to clamped names — the only shape a note request may carry. */
function noteWorkout(workout) {
  return {
    name: clamp(asString(workout?.name, ""), MAX_NAME_CHARS),
    type: clamp(asString(workout?.type, ""), MAX_NAME_CHARS),
    exercises: (Array.isArray(workout?.exercises) ? workout.exercises : [])
      .slice(0, MAX_EXERCISES)
      .map((exercise) => clamp(asString(exercise, ""), MAX_NAME_CHARS)),
  };
}

function parseRefineInput(data) {
  const board = data.board;
  if (board === null || typeof board !== "object" || Array.isArray(board)) {
    throw new HttpsError("invalid-argument", "missing-board");
  }
  if (JSON.stringify(board).length > MAX_BOARD_CHARS) throw new HttpsError("invalid-argument", "board-too-large");

  const rawMessages = Array.isArray(data.messages) ? data.messages : [];
  // Counted before any trimming, so a long chat cannot hide its early questions.
  const userTurns = rawMessages.filter((message) => message?.role !== "assistant").length;
  if (rawMessages.length > 2 * MAX_REFINE_TURNS || userTurns > MAX_REFINE_USER_MESSAGES) {
    throw new HttpsError("resource-exhausted", "conversation-limit-reached");
  }
  const messages = rawMessages
    .slice(-MAX_REFINE_TURNS)
    .map((message) => ({
      role: message?.role === "assistant" ? "assistant" : "user",
      text: clamp(asString(message?.text, ""), MAX_MESSAGE_CHARS).trim(),
    }))
    .filter((message) => message.text.length > 0);
  const lastMessage = messages[messages.length - 1];
  if (!lastMessage || lastMessage.role !== "user") throw new HttpsError("invalid-argument", "missing-message");

  const findings = (Array.isArray(data.findings) ? data.findings : [])
    .slice(0, MAX_FINDINGS)
    .map((finding) => clamp(asString(finding, ""), MAX_FINDING_CHARS).trim())
    .filter((finding) => finding.length > 0);

  const formVersion = Number.isInteger(data.formVersion) && data.formVersion > 0 ? data.formVersion : 1;

  return {
    board,
    findings,
    messages,
    language: clamp(asString(data.language, "English"), MAX_LANGUAGE_CHARS),
    formVersion,
  };
}

const asString = (value, fallback) => (typeof value === "string" ? value : fallback);
const clamp = (value, max) => (value.length > max ? value.slice(0, max) : value);

/** Keeps a thrown `HttpsError` intact; anything else becomes a generic internal error. */
const asHttpsError = (error) => (error instanceof HttpsError ? error : new HttpsError("internal", "unexpected"));
