"use strict";

/** Newest board form the proxy writes; a caller names the form it reads in `formVersion`. */
const CURRENT_FORM = 4;

/** The run of a fitness run as a movement of its own, the way form 1 carried it. */
const runMovement = (meters) => ({
  rawName: "",
  name: "running",
  segment: "round",
  targetValue: meters,
  targetUnit: "meters",
  targetValueWomen: 0,
  repRangeMax: 0,
  perSide: false,
  maxEffort: false,
  sets: [],
  loads: [],
  restAfterSetSec: 0,
  alternatives: [],
  complexParts: [],
});

/** Format names as a board writes them, for a block put back into text. */
const FORMAT_WORDS = {
  forTime: "For Time",
  amrap: "AMRAP",
  emom: "EMOM",
  deathBy: "Death By",
  tabata: "Tabata",
  intervals: "Intervals",
  roundsUntimed: "Rounds",
  maxEffort: "Max effort",
};

/** A warm-up or cool-down block written out line by line, the way form 3 carried it in text. */
function blockAsText(section) {
  const head = [FORMAT_WORDS[section.format] ?? section.format];
  if (section.roundCount > 0) head.push(`${section.roundCount} rounds`);
  if (section.workSec > 0) head.push(`${section.workSec}/${section.restSec} s`);
  if (section.everySec > 0) head.push(`every ${section.everySec} s`);
  if (section.timeCapMin > 0) head.push(`${section.timeCapMin} min`);
  if ((section.repScheme ?? []).length > 0) head.push(section.repScheme.join("-"));
  const lines = section.movements.map((movement) => {
    const amount = movement.targetValue > 0 ? `${movement.targetValue} ${movement.targetUnit} ` : "";
    const loads = (movement.loads ?? []).map((load) => `${load.men}${load.women > 0 ? `/${load.women}` : ""} ${load.unit}`);
    const sets = (movement.sets ?? []).map((set) => `${set.value} ${set.unit}`);
    const extra = [...loads, ...sets].join(", ");
    return `${amount}${movement.rawName || movement.name}${extra ? ` (${extra})` : ""}`;
  });
  return [head.join(" "), ...lines].join("\n");
}

/** A warm-up or cool-down section, the only kinds whose content form 3 reads from text. */
const isSideSection = (section) => section.kind === "warmup" || section.kind === "cooldown";

/** A distance or calorie piece, the one kind of side movement that stands as a block without a format word. */
const isDistancePiece = (movement) => ["meters", "km", "calories"].includes(movement.targetUnit) && movement.targetValue > 0;

/** A cap of about twice an easy pace: 10 min per km, 2 cal a minute, never under 3 min. */
const easyCapMinutes = (movement) => {
  const minutes =
    movement.targetUnit === "calories"
      ? movement.targetValue / 2
      : (movement.targetUnit === "km" ? movement.targetValue : movement.targetValue / 1000) * 10;
  return Math.max(3, Math.round(minutes));
};

/** A tabata with neither rounds nor a cap: the app cannot run it, so it is written out as text. */
const isEmptyTabata = (section) => section.format === "tabata" && !(section.roundCount > 0) && !(section.timeCapMin > 0);

/**
 * Holds a warm-up or cool-down to what the app can show, whatever the model wrote:
 * a format with no movements becomes plain text; movements with no format become a
 * forTime block when one is a distance or calorie piece, and text lines otherwise,
 * because the app builds a side block only from a format.
 */
function withSideBlocksComplete(board) {
  return {
    ...board,
    sections: board.sections.map((section) => {
      if (!isSideSection(section)) return section;
      if (section.format !== "none") {
        if (section.movements.length === 0) return { ...section, format: "none" };
        if (isEmptyTabata(section)) {
          const block = blockAsText(section);
          return { ...section, text: section.text ? `${section.text}\n${block}` : block, format: "none", movements: [] };
        }
        return section;
      }
      if (section.movements.length === 0) return section;
      const piece = section.movements.find(isDistancePiece);
      const lines = section.movements
        .filter((movement) => movement !== piece)
        .map((movement) => {
          const amount = movement.targetValue > 0 ? `${movement.targetValue} ${movement.targetUnit} ` : "";
          return `${amount}${movement.rawName || movement.name}`;
        });
      const text = [section.text, ...lines].filter(Boolean).join("\n");
      if (!piece) return { ...section, text, movements: [] };
      const invented = !(section.timeCapMin > 0);
      const cap = invented ? easyCapMinutes(piece) : section.timeCapMin;
      const uncertain = section.uncertain ?? [];
      return {
        ...section,
        text,
        format: "forTime",
        movements: [piece],
        roundCount: lines.length > 0 ? 0 : section.roundCount,
        repScheme: [],
        timeCapMin: cap,
        uncertain: invented && !uncertain.includes("timeCapMin") ? [...uncertain, "timeCapMin"] : uncertain,
      };
    }),
  };
}

/** What closes an open ladder: an ellipsis, "itd.", "etc" or "+1 every round". */
const OPEN_MARK = String.raw`(?:…|\.{3}|\bitd\b\.?|\betc\b\.?|\+\s*1\s*(?:reps?\s*)?(?:every|per|each)\s*round)`;

/** Three or more rungs followed by an open mark and no further number: "1-2-3-…", "2 - 4 - 6 itd.". */
const OPEN_LADDER = new RegExp(`(?<![\\d.,/])(\\d+(?:\\s*[-–]\\s*\\d+){2,})\\s*[-–]?\\s*${OPEN_MARK}(?!\\s*[-–]?\\s*\\d+\\s*[-–]\\s*\\d)`, "i");

/** Rungs that all rise or all fall; 10-9-8 ... 3-2-1 is a closed countdown and is cut off before this by its trailing numbers. */
const isMonotonic = (rungs) => {
  const steps = rungs.slice(1).map((rung, index) => rung - rungs[index]);
  return steps.every((step) => step > 0) || steps.every((step) => step < 0);
};

/** The notes with the quoted ladder (rungs and open mark) cut out and the rest kept as written; null when no ladder is quoted. */
const withoutQuotedLadder = (notes, rungs) => {
  const quoted = new RegExp(
    `(?<![\\d.,/–-])(?:ladder\\s*:?\\s*)?${rungs.join("\\s*[-–,]\\s*")}(?:\\s*[-–,]\\s*\\d+)*(?!\\d)\\s*[-–]?\\s*(?:${OPEN_MARK})?`,
    "i"
  );
  if (!quoted.test(notes)) return null;
  return notes.replace(quoted, "").replace(/[ \t]{2,}/g, " ").replace(/^[\s;,.]+|[\s;,]+$/g, "");
};

/** A block whose movements carry no numbers of their own, so a ladder can speak for them. */
const movementsAwaitLadder = (section) =>
  section.movements.length > 0 &&
  section.movements.every((movement) => !(movement.targetValue > 0) && (movement.sets ?? []).length === 0);

/**
 * Puts an open ladder where the form wants it, whatever the reader did with it.
 *
 * The reader is told to fill `repScheme` and to keep the ladder out of the notes, and
 * does either, both or neither from one scan to the next. So the rule is enforced here:
 * an open ladder found in the notes of a block that has no numbers becomes the ladder,
 * and the quote of it leaves the notes while the rest of them stays.
 */
function withLadderInItsField(board) {
  return {
    ...board,
    sections: board.sections.map((section) => {
      let shaped = section;
      const written = OPEN_LADDER.exec(shaped.notes ?? "");
      const found = written && written[1].split(/\s*[-–]\s*/).map(Number);
      if (found && isMonotonic(found) && (shaped.repScheme ?? []).length === 0 && movementsAwaitLadder(shaped)) {
        shaped = { ...shaped, repScheme: found, repSchemeContinues: true, roundCount: 0 };
      }
      const rungs = shaped.repScheme ?? [];
      if (!shaped.repSchemeContinues || rungs.length < 3) return shaped;
      const cut = withoutQuotedLadder(shaped.notes ?? "", rungs);
      return cut === null || cut === shaped.notes ? shaped : { ...shaped, notes: cut };
    }),
  };
}

/** True when `names` holds one name twice or more. */
const repeatsName = (names) => new Set(names).size < names.length;

/**
 * How the reader folded per-line counts into a ladder, or null when the ladder is real.
 *
 * "folded": one rung per movement and no movement keeps a count, so the rungs are the counts.
 * "copied": the movements kept their counts too and the ladder only repeats them, in order;
 * a movement with no count (an Rx+ variant the reader listed apart) does not break the copy.
 */
const foldedLineCounts = (section) => {
  const rungs = section.repScheme ?? [];
  // A real ladder never repeats a rung back to back; the folded counts do (21, 21, 15, 15).
  const repeatsRung = rungs.some((rung, index) => index > 0 && rung === rungs[index - 1]);
  const hasSets = section.movements.some((movement) => (movement.sets ?? []).length > 0);
  if (section.repSchemeContinues || section.roundCount > 0 || !repeatsRung || hasSets) return null;

  const counted = section.movements.filter((movement) => movement.targetValue > 0);
  const copiesCounts = counted.length === rungs.length && counted.every((movement, index) => movement.targetValue === rungs[index]);
  if (copiesCounts && repeatsName(counted.map((movement) => movement.name))) return "copied";

  const oneRungPerMovement = rungs.length === section.movements.length;
  if (oneRungPerMovement && counted.length === 0 && repeatsName(section.movements.map((movement) => movement.name))) return "folded";
  return null;
};

/**
 * Gives each line back its own count when the reader turned the counts into a ladder.
 *
 * "21 hang squat clean, 21 pull-ups, 15 hang squat clean, 15 C2B, 9 …, 9 …" is six lines
 * done once each, but reads like 21-15-9; a ladder there makes the app count every rung
 * for every movement.
 */
function withLineCountsOutOfLadder(board) {
  return {
    ...board,
    sections: board.sections.map((section) => {
      const shape = foldedLineCounts(section);
      if (shape === null) return section;
      const rungs = section.repScheme;
      const movements =
        shape === "folded" ? section.movements.map((movement, index) => ({ ...movement, targetValue: rungs[index] })) : section.movements;
      return { ...section, repScheme: [], roundCount: 1, movements };
    }),
  };
}

/** A block note naming a one-rep max: "Build to 1-rep max", "1RM", "heavy single". */
const NAMES_ONE_REP_MAX = /\b1\s*-?\s*rep\s*max\b|\b1\s*-?\s*rm\b|heavy single/i;

/** One set of one rep marked max: "build to a 1-rep max", where the athlete raises the load, never the reps. */
const isHeavySingle = (sets, notes) =>
  sets.length === 1 &&
  sets[0].maxEffort === true &&
  !(sets[0].load > 0) &&
  (sets[0].value === 1 || (sets[0].value === 0 && NAMES_ONE_REP_MAX.test(notes ?? "")));

/**
 * Turns "build to 1RM" back into a plain set of one, so the app asks for its load.
 *
 * The reader marks it maxEffort, which the app reads as "max reps" and shows "max" with no load to enter.
 */
function withHeavySingleAsLoad(board) {
  return {
    ...board,
    sections: board.sections.map((section) => ({
      ...section,
      movements: section.movements.map((movement) =>
        isHeavySingle(movement.sets ?? [], section.notes)
          ? { ...movement, maxEffort: false, sets: [{ ...movement.sets[0], value: 1, maxEffort: false }] }
          : movement
      ),
    })),
  };
}

/** An unequal pair closing a movement's raw name, the way a board prints its load: "Wall Balls 9/6", "@ 22,5/15 kg". */
const TRAILING_PAIR = /[a-z].*?(\d+(?:[.,]\d+)?)\s*\/\s*(\d+(?:[.,]\d+)?)\s*(kg|lb)?\s*$/i;

/** A men / women rep pair written before the name: "21/15 wall balls", "12/9 cal row". */
const LEADING_PAIR = /^\s*\d+(?:[.,]\d+)?\s*\/\s*\d+/;

/** Gear a trailing pair can be the weight of: "Wall Balls 9/6", "KB Swings 24/16", "Prowler Push 90/60". */
const LOAD_GEAR =
  /\b(?:wall-?balls?|med-?balls?|balls?|kbs?|kettle-?bells?|dbs?|dumb?-?bells?|barbells?|bbs?|sandbags?|sleds?|prowlers?|plates?)\b|\b(?:hantl|sztang|piłk)/i;

/** Cardio, distance and calorie movements: a pair after the name is a count of calories or metres, gear in the name or not. */
const DISTANCE_OR_CAL = /\b(?:cals?|calories?|bike|ski|run(?:ning)?|jog|swim|erg|walk|miles?|km|met(?:er|re)s?)\b|\brow(?:ing)?\b(?<!\b(?:db|dumbbell|kb|kettlebell|barbell|bb|bent-?over|pendlay)s?\s+row(?:ing)?\b)/i;

/** A rep count written first on the line: "15 Wall Balls 9/6". */
const LEADING_REPS = /^\s*(\d+(?:[.,]\d+)?)\s+(?=[a-z])/i;

/** A pair written anywhere in a name. */
const ANY_PAIR = /\d\s*\/\s*\d/;

/** Heights and holds whose trailing pair is never a load, gear in the name or not ("Box Jump 24/20", "Plank 60/45"). */
const HEIGHT_OR_HOLD = /\b(?:jump|step|plank|hang|hold|sit|carry|crawl)/i;

const asNumber = (written) => Number(written.replace(",", "."));

/**
 * Keeps a printed load out of the rep fields, whatever the reader did with it.
 *
 * The reader mixes up "21/15 wall balls" (reps) with "Wall Balls 9/6" (a ball weight) and copies a load's
 * women value into targetValueWomen. On gear (or with a kg / lb suffix) a pair after the name that sits in the
 * rep fields moves to loads; heights, holds, calories, metres and seconds never become loads.
 */
function withLoadsOutOfReps(board) {
  return {
    ...board,
    sections: board.sections.map((section) => ({
      ...section,
      movements: (section.movements ?? []).map((movement) => {
        const rawName = movement.rawName ?? "";
        const loads = movement.loads ?? [];
        const countsReps = (movement.targetUnit ?? "reps") === "reps";
        if (loads.length > 0) {
          const copied =
            countsReps &&
            movement.targetValueWomen > 0 &&
            !LEADING_PAIR.test(rawName) &&
            loads.some((load) => load.women === movement.targetValueWomen);
          return copied ? { ...movement, targetValueWomen: 0 } : movement;
        }
        const pair = TRAILING_PAIR.exec(rawName);
        if (!pair || !countsReps) return movement;
        const kind = `${rawName} ${movement.name ?? ""}`;
        // An explicit kg / lb suffix is a weight on its own; without one only gear in the name makes it a load.
        if (HEIGHT_OR_HOLD.test(kind) || DISTANCE_OR_CAL.test(kind) || !(pair[3] || LOAD_GEAR.test(kind))) return movement;
        const [men, women] = [asNumber(pair[1]), asNumber(pair[2])];
        if (men === women) return movement;
        // A second pair before this one ("20/14 lb to 10/9", "14/9 @ 10/9") makes it a height or a target, not the load.
        const before = rawName.slice(0, rawName.length - pair[0].length) + pair[0].slice(0, pair[0].lastIndexOf(pair[1], pair[0].length - 1));
        if (ANY_PAIR.test(before.replace(LEADING_PAIR, "").replace(/^\s*\d+\S*/, ""))) return movement;
        const unit = (pair[3] ?? "kg").toLowerCase();
        if (men >= 150 && unit === "kg" && !/\b(?:sleds?|prowlers?)\b/i.test(kind)) return movement;
        const load = { tier: "rx", men, women, unit };
        const [tv, tvW] = [movement.targetValue, movement.targetValueWomen];
        const written = LEADING_REPS.exec(rawName);
        if (tvW === women) return { ...movement, targetValue: tv === men ? (written ? asNumber(written[1]) : 0) : tv, targetValueWomen: 0, loads: [load] };
        if (tv === men && tvW === 0) return { ...movement, targetValue: written ? asNumber(written[1]) : 0, loads: [load] };
        return movement;
      }),
    })),
  };
}

/** An open ladder as the note form 2 carried it: "Ladder 1-2-3-4-5-6-…". */
const ladderNote = (rungs) => `Ladder ${rungs.join("-")}-…`;

/**
 * Shapes a board for the form the caller reads.
 *
 * Form 4 added a format block to warm-up and cool-down: a build below it reads only their
 * text, so the block is written out in text and its format and movements are cleared.
 * Form 3 added `repSchemeContinues`: a build below it would expand the open ladder
 * into a closed one and stop at its last rung, so the ladder goes back into the notes.
 * Form 2 added `runBeforeEachMeters`: a build on form 1 would drop the run, so the
 * run is written out before every station, which is what form 1 always carried.
 */
function boardForForm(board, formVersion) {
  if (formVersion >= CURRENT_FORM) return board;
  return {
    ...board,
    sections: board.sections.map((section) => {
      let shaped = { ...section };
      if (formVersion < 4 && isSideSection(shaped) && shaped.format !== "none" && shaped.movements.length > 0) {
        const block = blockAsText(shaped);
        shaped = { ...shaped, text: !shaped.text ? block : shaped.kind === "cooldown" ? `${block}\n${shaped.text}` : `${shaped.text}\n${block}`, format: "none", movements: [] };
      }
      if (formVersion < 3) {
        if (shaped.repSchemeContinues) {
          const note = ladderNote(shaped.repScheme);
          shaped = { ...shaped, repScheme: [], notes: shaped.notes ? `${note}; ${shaped.notes}` : note };
        }
        shaped.repSchemeContinues = false;
      }
      if (formVersion < 2) {
        const meters = shaped.runBeforeEachMeters;
        if (meters > 0) {
          shaped.movements = shaped.movements.flatMap((station) => [runMovement(meters), station]);
        }
        shaped.runBeforeEachMeters = 0;
      }
      return shaped;
    }),
  };
}

module.exports = { boardForForm, withHeavySingleAsLoad, withLadderInItsField, withLineCountsOutOfLadder, withLoadsOutOfReps, withSideBlocksComplete, CURRENT_FORM };
