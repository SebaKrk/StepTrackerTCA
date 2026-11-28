// Author: Sebastian Ściuba
"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");

const { sideRequestsOf, boardSection } = require("../src/sideBuilder");
const { boardSchema } = require("../src/boardSchema");

const sectionSchema = boardSchema.properties.sections.items;
const movementSchema = sectionSchema.properties.movements.items;

// --- sideRequestsOf ---------------------------------------------------------------------------

test("sideRequestsOf returns an empty list when the reply has no requests", () => {
  assert.deepEqual(sideRequestsOf({}), []);
  assert.deepEqual(sideRequestsOf({ sideRequests: null }), []);
  assert.deepEqual(sideRequestsOf({ sideRequests: "warmup" }), []);
});

test("sideRequestsOf trims the request text", () => {
  assert.deepEqual(sideRequestsOf({ sideRequests: [{ kind: "warmup", request: "  shorter  " }] }), [{ kind: "warmup", request: "shorter" }]);
});

test("sideRequestsOf keeps only the last request of a kind and the first position of the kind", () => {
  const reply = {
    sideRequests: [
      { kind: "warmup", request: "first" },
      { kind: "cooldown", request: "stretch" },
      { kind: "warmup", request: "last" },
    ],
  };
  assert.deepEqual(sideRequestsOf(reply), [
    { kind: "warmup", request: "last" },
    { kind: "cooldown", request: "stretch" },
  ]);
});

test("sideRequestsOf cuts a request at 1000 characters", () => {
  const [entry] = sideRequestsOf({ sideRequests: [{ kind: "cooldown", request: "x".repeat(1500) }] });
  assert.equal(entry.request.length, 1000);
});

test("sideRequestsOf leaves a request of exactly 1000 characters whole", () => {
  const [entry] = sideRequestsOf({ sideRequests: [{ kind: "cooldown", request: "y".repeat(1000) }] });
  assert.equal(entry.request.length, 1000);
});

test("sideRequestsOf ignores entries of another kind", () => {
  const reply = {
    sideRequests: [
      { kind: "strength", request: "a" },
      { kind: "WARMUP", request: "b" },
      { kind: undefined, request: "c" },
      { request: "d" },
    ],
  };
  assert.deepEqual(sideRequestsOf(reply), []);
});

test("sideRequestsOf ignores malformed entries and blank requests", () => {
  const reply = {
    sideRequests: [null, undefined, "warmup", { kind: "warmup", request: 5 }, { kind: "warmup", request: "   " }, { kind: "warmup" }],
  };
  assert.deepEqual(sideRequestsOf(reply), []);
});

test("sideRequestsOf lets a blank later entry leave the earlier valid request alone", () => {
  const reply = { sideRequests: [{ kind: "warmup", request: "keep me" }, { kind: "warmup", request: "  " }] };
  assert.deepEqual(sideRequestsOf(reply), [{ kind: "warmup", request: "keep me" }]);
});

// --- boardSection -----------------------------------------------------------------------------

const unitFamilies = [
  ["reps", "air squats", 20],
  ["calories", "row", 12],
  ["meters", "running", 400],
  ["seconds", "plank", 45],
];

const built = (block, extra = {}) => ({
  lines: ["5 min easy row"],
  block: block ? [block] : [],
  blockFirst: false,
  writtenDurationMin: 10,
  change: "built",
  ...extra,
});

const tabata = (movements) => ({ format: "tabata", timeCapMin: 4, roundCount: 8, workSec: 20, restSec: 10, everySec: 0, movements });

test("boardSection fills every key the board schema requires, with and without a block", () => {
  for (const kind of ["warmup", "cooldown"]) {
    for (const input of [built(null), built(tabata([{ name: "air squats", targetValue: 0, targetUnit: "reps" }]))]) {
      const result = boardSection(kind, input);
      for (const key of sectionSchema.required) assert.ok(key in result, `section key ${key}`);
      for (const move of result.movements) for (const key of movementSchema.required) assert.ok(key in move, `movement key ${key}`);
    }
  }
});

test("boardSection names the section by kind", () => {
  assert.equal(boardSection("warmup", built(null)).name, "Warm-up");
  assert.equal(boardSection("cooldown", built(null)).name, "Cool-down");
  assert.equal(boardSection("cooldown", built(null)).kind, "cooldown");
});

test("boardSection without a block is plain text with format none and no order flag", () => {
  const result = boardSection("warmup", built(null, { lines: ["5 min row", "  ", 7, "10 air squats"] }));
  assert.equal(result.format, "none");
  assert.deepEqual(result.movements, []);
  assert.equal(result.timeCapMin, 0);
  assert.equal(result.roundCount, 0);
  assert.equal(result.text, "5 min row\n10 air squats");
  assert.equal(result.writtenDurationMin, 10);
  assert.ok(!("sideBlockFirst" in result));
});

test("boardSection tolerates lines and block that are not arrays", () => {
  const result = boardSection("cooldown", { lines: "oops", block: "oops", writtenDurationMin: 5 });
  assert.equal(result.text, "");
  assert.equal(result.format, "none");
  assert.deepEqual(result.movements, []);
});

test("boardSection copies the block's format, timing and rounds", () => {
  const result = boardSection("warmup", built(tabata([{ name: "air squats", targetValue: 0, targetUnit: "reps" }])));
  assert.equal(result.format, "tabata");
  assert.equal(result.timeCapMin, 4);
  assert.equal(result.roundCount, 8);
  assert.equal(result.workSec, 20);
  assert.equal(result.restSec, 10);
  assert.equal(result.everySec, 0);
});

for (const [unit, name, value] of unitFamilies) {
  test(`boardSection keeps the ${unit} unit and value of a block movement`, () => {
    const block = { format: "amrap", timeCapMin: 5, roundCount: 0, workSec: 0, restSec: 0, everySec: 0, movements: [{ name, targetValue: value, targetUnit: unit }] };
    const [move] = boardSection("warmup", built(block)).movements;
    assert.equal(move.name, name);
    assert.equal(move.rawName, name);
    assert.equal(move.targetValue, value);
    assert.equal(move.targetUnit, unit);
    assert.equal(move.targetValueWomen, 0);
    assert.deepEqual(move.loads, []);
    assert.deepEqual(move.sets, []);
    assert.equal(move.segment, "round");
  });
}

test("boardSection sets the order flag from blockFirst only when there is a block", () => {
  const block = tabata([{ name: "air squats", targetValue: 0, targetUnit: "reps" }]);
  assert.equal(boardSection("warmup", built(block, { blockFirst: true })).sideBlockFirst, true);
  assert.equal(boardSection("warmup", built(block, { blockFirst: false })).sideBlockFirst, false);
  assert.equal(boardSection("warmup", built(block, { blockFirst: undefined })).sideBlockFirst, false);
});

test("boardSection has no uncertain fields and no notes", () => {
  const result = boardSection("warmup", built(null));
  assert.deepEqual(result.uncertain, []);
  assert.equal(result.notes, "");
  assert.equal(result.label, "");
});
