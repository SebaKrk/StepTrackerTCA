// Author: Sebastian Ściuba
"use strict";

// The scan chain and the chat chain live inline in index.js and are not exported, so they are rebuilt here
// in the same order, and a source check pins that index.js still wires them that way.

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const { boardForForm, withHeavySingleAsLoad, withLadderInItsField, withLineCountsOutOfLadder, withLoadsOutOfReps, withSideBlocksComplete, CURRENT_FORM } = require("../src/boardCompat");
const { movement, section, board, rxLoad } = require("./helpers/movements");
const { knownIssue } = require("./helpers/knownIssue");

const scanChain = (parsed, formVersion = CURRENT_FORM) => boardForForm(withSideBlocksComplete(withLadderInItsField(withLineCountsOutOfLadder(withHeavySingleAsLoad(withLoadsOutOfReps(parsed))))), formVersion);
const chatChain = (proposed, formVersion = CURRENT_FORM) => boardForForm(withSideBlocksComplete(withLadderInItsField(withLineCountsOutOfLadder(withHeavySingleAsLoad(withLoadsOutOfReps(proposed))))), formVersion);

const indexSource = fs.readFileSync(path.join(__dirname, "../index.js"), "utf8").replace(/\s+/g, " ");

// --- wiring ---

test("index.js wires the scan chain as load guard, heavy single, line counts, ladder, side blocks, form", () => {
  assert.ok(indexSource.includes("boardForForm(withSideBlocksComplete(withLadderInItsField(withLineCountsOutOfLadder(withHeavySingleAsLoad(withLoadsOutOfReps(parsed))))), formVersion)"));
});

test("index.js wires the chat chain as loads, heavy single, line counts, ladder, side blocks, form", () => {
  assert.ok(indexSource.includes("boardForForm(withSideBlocksComplete(withLadderInItsField(withLineCountsOutOfLadder(withHeavySingleAsLoad(withLoadsOutOfReps(proposed))))), input.formVersion)"));
});

// --- board A: strength, AMRAP with a dumbbell load, 21-15-9 wall balls ---

const dbSnatch = (overrides = {}) =>
  movement({ rawName: "12 DB Snatch @ 22,5/15", name: "dumbbell snatch", targetValue: 12, loads: [rxLoad(22.5, 15)], ...overrides });

const wallBalls = (overrides = {}) => movement({ rawName: "Wall Balls 9/6", name: "wall ball", loads: [rxLoad(9, 6)], ...overrides });

const boardA = (moves = {}) =>
  board([
    section({ kind: "strength", name: "Strength", movements: [movement({ name: "back squat", sets: [] })] }),
    section({ name: "WOD 1", format: "amrap", timeCapMin: 12, movements: [moves.snatch ?? dbSnatch()] }),
    section({ name: "WOD 2", format: "forTime", timeCapMin: 8, repScheme: [21, 15, 9], movements: [moves.wallBalls ?? wallBalls()] }),
  ]);

test("board A read correctly comes out of the scan chain as it went in", () => {
  const input = boardA();
  assert.deepEqual(scanChain(structuredClone(input)), input);
});

test("board A keeps its loads, ladder and rep fields", () => {
  const out = scanChain(boardA());
  const [snatch] = out.sections[1].movements;
  assert.equal(snatch.targetValue, 12);
  assert.equal(snatch.targetValueWomen, 0);
  assert.deepEqual(snatch.loads, [rxLoad(22.5, 15)]);
  const [balls] = out.sections[2].movements;
  assert.equal(balls.targetValue, 0);
  assert.deepEqual(balls.loads, [rxLoad(9, 6)]);
  assert.deepEqual(out.sections[2].repScheme, [21, 15, 9]);
});

test("the scan chain does not mutate its input and is idempotent", () => {
  const input = boardA({ wallBalls: wallBalls({ loads: [], targetValue: 9, targetValueWomen: 6 }) });
  const snapshot = structuredClone(input);
  const once = scanChain(input);
  assert.deepEqual(input, snapshot);
  assert.deepEqual(scanChain(once), once);
});

test("a wall ball load read into the rep fields is fixed by the scan chain", () => {
  const out = scanChain(boardA({ wallBalls: wallBalls({ loads: [], targetValue: 9, targetValueWomen: 6 }) }));
  assert.deepEqual(out.sections[2].movements[0].loads, [rxLoad(9, 6)]);
});

test("board A with the dumbbell load lost (12 reps, women 15, no loads) is repaired by the scan chain", () => {
  const out = scanChain(boardA({ snatch: dbSnatch({ rawName: "DB Snatch @ 22,5/15", loads: [], targetValueWomen: 15 }) }));
  const [snatch] = out.sections[1].movements;
  assert.equal(snatch.targetValue, 12);
  assert.equal(snatch.targetValueWomen, 0);
  assert.deepEqual(snatch.loads, [rxLoad(22.5, 15)]);
});

test("the chat chain keeps board A as it is", () => {
  const input = boardA();
  assert.deepEqual(chatChain(structuredClone(input)), input);
});

test("the chat chain repairs a wall ball load read into the rep fields", () => {
  const out = chatChain(boardA({ wallBalls: wallBalls({ loads: [], targetValue: 9, targetValueWomen: 6 }) }));
  assert.deepEqual(out.sections[2].movements[0].loads, [rxLoad(9, 6)]);
});

// --- side blocks through the whole chain ---

test("a warm-up written first stays first and a cool-down last", () => {
  const warm = section({ kind: "warmup", name: "Warm-up", text: "5 min easy" });
  const cool = section({ kind: "cooldown", name: "Cool-down", text: "stretch" });
  const out = scanChain(board([warm, ...boardA().sections, cool]));
  assert.deepEqual(out.sections.map((s) => s.kind), ["warmup", "strength", "conditioning", "conditioning", "cooldown"]);
});

knownIssue("a warm-up movement with a printed load keeps the load through the chain", "G-16: a side movement without a format is flattened to text", () => {
  const warm = section({ kind: "warmup", name: "Warm-up", movements: [wallBalls()] });
  const out = scanChain(board([warm]));
  assert.equal(out.sections[0].movements.flatMap((m) => m.loads).length, 1);
});

test("the chat chain keeps a Cal Row, Run, Plank and Box Jump split out of loads", () => {
  const moves = [
    movement({ rawName: "Cal Row 15/12", name: "rowing", targetUnit: "calories", targetValue: 15, targetValueWomen: 12 }),
    movement({ rawName: "Run 400/200", name: "running", targetUnit: "meters", targetValue: 400, targetValueWomen: 200 }),
    movement({ rawName: "Plank 60/45", name: "plank", targetUnit: "seconds", targetValue: 60, targetValueWomen: 45 }),
    movement({ rawName: "Box Jump 24/20", name: "box jump", targetValue: 24, targetValueWomen: 20 }),
  ];
  const input = board([section({ movements: moves })]);
  assert.deepEqual(chatChain(structuredClone(input)), input);
});
