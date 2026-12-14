// Author: Sebastian Ściuba
"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const { boardForForm, withHeavySingleAsLoad, withLadderInItsField, withLineCountsOutOfLadder, withLoadsOutOfReps, withSideBlocksComplete, CURRENT_FORM } = require("../src/boardCompat");
const { movement, section, board, rxLoad, throughOneMovement } = require("./helpers/movements");
const { check } = require("./helpers/knownIssue");

const guarded = (moved, sectionOverrides) => throughOneMovement(withLoadsOutOfReps, moved, sectionOverrides);

// --- withLoadsOutOfReps: one table over every unit family ---

/** A pair that is not a load: the movement must come out exactly as it went in. */
const SAME = "same";

/**
 * rawName / name as the reader writes them, the numbers it put in the rep fields, and the
 * wanted result: SAME, or { tv, tvW, loads }.
 */
const PAIR_CASES = [
  // Calories: never a load, whether the reader typed the unit right or wrong.
  { rawName: "Cal Row 15/12", name: "rowing", unit: "calories", tv: 15, tvW: 12, want: SAME },
  { rawName: "Cal Row 15/12", name: "rowing", unit: "reps", tv: 15, tvW: 12, want: SAME },
  { rawName: "Cal Bike 12/9", name: "cycling", unit: "calories", tv: 12, tvW: 9, want: SAME },
  { rawName: "Cal Echo Bike 12/9", name: "echo bike", unit: "reps", tv: 12, tvW: 9, want: SAME },
  { rawName: "Echo Bike 15/12", name: "echo bike", unit: "calories", tv: 15, tvW: 12, want: SAME },
  { rawName: "AAB 12/9", name: "assault bike", unit: "calories", tv: 12, tvW: 9, want: SAME },
  { rawName: "Ski 15/12", name: "ski erg", unit: "calories", tv: 15, tvW: 12, want: SAME },
  { rawName: "Ski 15/12", name: "ski erg", unit: "reps", tv: 15, tvW: 12, want: SAME },
  // Metres: never a load.
  { rawName: "Run 400/200", name: "running", unit: "meters", tv: 400, tvW: 200, want: SAME },
  { rawName: "Run 400/200", name: "running", unit: "reps", tv: 400, tvW: 200, want: SAME },
  { rawName: "Row 500/400 m", name: "rowing", unit: "meters", tv: 500, tvW: 400, want: SAME },
  { rawName: "Farmer Carry 40/20 m", name: "farmer carry", unit: "meters", tv: 40, tvW: 20, want: SAME },
  // Seconds: never a load.
  { rawName: "Plank 60/45", name: "plank", unit: "seconds", tv: 60, tvW: 45, want: SAME },
  { rawName: "Wall Sit 60/45", name: "wall sit", unit: "seconds", tv: 60, tvW: 45, want: SAME },
  { rawName: "Plank 60/45", name: "plank", unit: "reps", tv: 60, tvW: 45, want: SAME },
  { rawName: "Wall Sit 60/45", name: "wall sit", unit: "reps", tv: 60, tvW: 45, want: SAME },
  { rawName: "Dead Hang 60/45", name: "dead hang", unit: "reps", tv: 60, tvW: 45, want: SAME },
  // Heights: the model read the real rep count (12) and left the height out of the rep fields.
  { rawName: 'Box Jump 24/20"', name: "box jump", unit: "reps", tv: 12, tvW: 0, want: SAME },
  { rawName: "Box Jump 24/20 in", name: "box jump", unit: "reps", tv: 12, tvW: 0, want: SAME },
  { rawName: "Box Jump 60/50 cm", name: "box jump", unit: "reps", tv: 12, tvW: 0, want: SAME },
  { rawName: "Step-ups 20/15 in", name: "step-up", unit: "reps", tv: 10, tvW: 0, want: SAME },
  { rawName: "Box Step Over 24/20", name: "box step over", unit: "reps", tv: 10, tvW: 0, want: SAME },
  // Reps by men / women: never a load. The prompt allows a load after the name on a rep movement, so the guard is the only defence here.
  { rawName: "Pull-ups 15/10", name: "pull-up", unit: "reps", tv: 15, tvW: 10, want: SAME },
  { rawName: "Burpees 20/15", name: "burpee", unit: "reps", tv: 20, tvW: 15, want: SAME },
  { rawName: "Double Unders 60/40", name: "double under", unit: "reps", tv: 60, tvW: 40, want: SAME },
  { rawName: "Sit-ups 30/20", name: "sit-up", unit: "reps", tv: 30, tvW: 20, want: SAME },
  { rawName: "Rope Climb 15/12", name: "rope climb", unit: "reps", tv: 15, tvW: 12, want: SAME },
  { rawName: "Toes to Bar 15/10", name: "toes to bar", unit: "reps", tv: 15, tvW: 10, want: SAME },
  // Other unit families written with a pair: never a load.
  { rawName: "Run 0.4/0.3 km", name: "running", unit: "km", tv: 0.4, tvW: 0.3, want: SAME },
  { rawName: "Run 2/1.5 km", name: "running", unit: "km", tv: 2, tvW: 1.5, want: SAME },
  { rawName: "Plank 1/1 min", name: "plank", unit: "minutes", tv: 1, tvW: 1, want: SAME },
  { rawName: "Plank 2/1 min", name: "plank", unit: "minutes", tv: 2, tvW: 1, want: SAME },
  { rawName: "Run 3/2 laps", name: "running", unit: "laps", tv: 3, tvW: 2, want: SAME },
  { rawName: "Row 1/0.8 mile", name: "rowing", unit: "reps", tv: 1, tvW: 0.8, want: SAME },
  { rawName: "Run 400/300 yd", name: "running", unit: "reps", tv: 400, tvW: 300, want: SAME },
  // Equal pairs are reps per side or a plain pair, never an unequal load.
  { rawName: "DB Lunges 15/15", name: "dumbbell lunge", unit: "reps", tv: 15, tvW: 15, want: SAME },
  { rawName: "Goblet Squats 22,5/22,5", name: "goblet squat", unit: "reps", tv: 22.5, tvW: 22.5, want: SAME },
  // A pair before the name is a men / women count, whatever the movement.
  { rawName: "21/15 Wall Balls", name: "wall ball", unit: "reps", tv: 21, tvW: 15, want: SAME },
  { rawName: "12/9 Cal Row", name: "rowing", unit: "calories", tv: 12, tvW: 9, want: SAME },
  { rawName: "400/200 m Run", name: "running", unit: "meters", tv: 400, tvW: 200, want: SAME },
  { rawName: "60/45 s Plank", name: "plank", unit: "seconds", tv: 60, tvW: 45, want: SAME },
  { rawName: "24/20 Box Jump", name: "box jump", unit: "reps", tv: 24, tvW: 20, want: SAME },
  { rawName: "20/15 Burpees", name: "burpee", unit: "reps", tv: 20, tvW: 15, want: SAME },
  // A printed ball / bell / bar / sled weight after the name: a load, not reps.
  { rawName: "Wall Balls 9/6", name: "wall ball", unit: "reps", tv: 9, tvW: 6, want: { tv: 0, tvW: 0, loads: [rxLoad(9, 6)] } },
  { rawName: "Wall Ball Throws 9/6", name: "wall ball throw", unit: "reps", tv: 9, tvW: 6, want: { tv: 0, tvW: 0, loads: [rxLoad(9, 6)] } },
  { rawName: "Medicine Ball Throw 9/6", name: "medicine ball throw", unit: "reps", tv: 9, tvW: 6, want: { tv: 0, tvW: 0, loads: [rxLoad(9, 6)] } },
  { rawName: "KB Swings 24/16", name: "kettlebell swing", unit: "reps", tv: 24, tvW: 16, want: { tv: 0, tvW: 0, loads: [rxLoad(24, 16)] } },
  { rawName: "Barbell Row 60/40", name: "barbell row", unit: "reps", tv: 60, tvW: 40, want: { tv: 0, tvW: 0, loads: [rxLoad(60, 40)] } },
  { rawName: "Prowler Push 90/60", name: "sled push", unit: "reps", tv: 90, tvW: 60, want: { tv: 0, tvW: 0, loads: [rxLoad(90, 60)] } },
  { rawName: "Thrusters 95/65 lb", name: "thruster", unit: "reps", tv: 95, tvW: 65, want: { tv: 0, tvW: 0, loads: [rxLoad(95, 65, "lb")] } },
  { rawName: "Thrusters 43/30 kg", name: "thruster", unit: "reps", tv: 43, tvW: 30, want: { tv: 0, tvW: 0, loads: [rxLoad(43, 30)] } },
  { rawName: "Wall Balls 9 / 6", name: "wall ball", unit: "reps", tv: 9, tvW: 6, want: { tv: 0, tvW: 0, loads: [rxLoad(9, 6)] } },
  { rawName: "Wall Balls 20/14 lb", name: "wall ball", unit: "reps", tv: 20, tvW: 14, want: { tv: 0, tvW: 0, loads: [rxLoad(20, 14, "lb")] } },
  { rawName: "Thrusters 95/65#", name: "thruster", unit: "reps", tv: 95, tvW: 65, want: { tv: 0, tvW: 0, loads: [rxLoad(95, 65, "lb")] }, todo: "S-B6: '#' is not recognised as pounds" },
  { rawName: "Back Squat 80/70%", name: "back squat", unit: "reps", tv: 80, tvW: 70, want: SAME },
  { rawName: "Dumbbell Step-Over 22,5/15", name: "dumbbell step over", unit: "reps", tv: 22.5, tvW: 15, want: SAME },
  { rawName: "Burpee Box Jump Over 24/20", name: "burpee box jump over", unit: "reps", tv: 24, tvW: 20, want: SAME },
  // The load is printed after the name while the rep count sits elsewhere on the line.
  { rawName: "12 DB Snatch @ 22,5/15", name: "dumbbell snatch", unit: "reps", tv: 12, tvW: 15, want: { tv: 12, tvW: 0, loads: [rxLoad(22.5, 15)] } },
  { rawName: "DB Snatch @ 22,5/15", name: "dumbbell snatch", unit: "reps", tv: 12, tvW: 15, want: { tv: 12, tvW: 0, loads: [rxLoad(22.5, 15)] } },
  { rawName: "15 KB Swings 24/16", name: "kettlebell swing", unit: "reps", tv: 15, tvW: 16, want: { tv: 15, tvW: 0, loads: [rxLoad(24, 16)] } },
  { rawName: "15 KB Swings 24/16", name: "kettlebell swing", unit: "reps", tv: 15, tvW: 0, want: { tv: 15, tvW: 0, loads: [rxLoad(24, 16)] }, todo: "G-1+G-5: not repaired by design, the pair has no copy in the rep fields to anchor on" },
  { rawName: "DB Snatch @ 22,5/15", name: "dumbbell snatch", unit: "reps", tv: 12, tvW: 0, want: { tv: 12, tvW: 0, loads: [rxLoad(22.5, 15)] }, todo: "G-1: not repaired by design, the pair has no copy in the rep fields to anchor on" },
  { rawName: "DB Snatch @ 22,5/15", name: "dumbbell snatch", unit: "reps", tv: 0, tvW: 0, want: { tv: 0, tvW: 0, loads: [rxLoad(22.5, 15)] }, todo: "G-5: not repaired by design, the pair sits only in rawName" },
  { rawName: "Wall Balls 9/6", name: "wall ball", unit: "reps", tv: 0, tvW: 6, want: { tv: 0, tvW: 0, loads: [rxLoad(9, 6)] } },
  { rawName: "Wall Balls 9/6", name: "wall ball", unit: "reps", tv: 9, tvW: 0, want: { tv: 0, tvW: 0, loads: [rxLoad(9, 6)] } },
  { rawName: "KB Swings 24/16", name: "kettlebell swing", unit: "reps", tv: 0, tvW: 16, want: { tv: 0, tvW: 0, loads: [rxLoad(24, 16)] } },
];

for (const c of PAIR_CASES) {
  const label = c.want === SAME ? "keeps it as it is" : "moves the pair into loads";
  check(`${c.rawName} read as ${c.unit} (${c.tv}/${c.tvW}): ${label}`, c.todo, () => {
    const input = movement({ rawName: c.rawName, name: c.name, targetUnit: c.unit, targetValue: c.tv, targetValueWomen: c.tvW });
    const out = guarded(input);
    if (c.want === SAME) {
      assert.deepEqual(out, input);
      assert.deepEqual(out.loads, []);
    } else {
      assert.equal(out.targetValue, c.want.tv);
      assert.equal(out.targetValueWomen, c.want.tvW);
      assert.deepEqual(out.loads, c.want.loads);
      assert.equal(out.targetUnit, "reps");
    }
  });
}

// A height read into the rep fields or into loads is the realistic bad reading (S-B1): it belongs in notes.
check("a box height read into the rep fields is not kept as a 24 / 20 rep count", "S-B1: the guard has no height rule", () => {
  const out = guarded(movement({ rawName: 'Box Jump 24/20"', name: "box jump", targetValue: 24, targetValueWomen: 20 }));
  assert.ok(!(out.targetValue === 24 && out.targetValueWomen === 20 && out.targetUnit === "reps"));
});

check("a box height read into loads as kg does not stay a load", "S-B1: the guard has no height rule", () => {
  const out = guarded(movement({ rawName: 'Box Jump 24/20"', name: "box jump", targetValue: 12, loads: [rxLoad(24, 20)] }));
  assert.deepEqual(out.loads, []);
});

test("a load pair with a decimal comma becomes a decimal number", () => {
  const out = guarded(movement({ rawName: "Wall Balls 9,5/6,5", name: "wall ball", targetValue: 9.5, targetValueWomen: 6.5 }));
  assert.deepEqual(out.loads, [rxLoad(9.5, 6.5)]);
});

test("a load pair with a decimal point becomes a decimal number", () => {
  const out = guarded(movement({ rawName: "DB Snatch 22.5/15", name: "dumbbell snatch", targetValue: 22.5, targetValueWomen: 15 }));
  assert.deepEqual(out.loads, [rxLoad(22.5, 15)]);
});

test("a pair with the unit written in capitals gets the lower-case unit", () => {
  const out = guarded(movement({ rawName: "Thrusters 95/65 LB", name: "thruster", targetValue: 95, targetValueWomen: 65 }));
  assert.equal(out.loads[0].unit, "lb");
});

test("a loads list the reader filled is never replaced", () => {
  const input = movement({ rawName: "Wall Balls 9/6", name: "wall ball", targetValue: 12, loads: [rxLoad(10, 7)] });
  assert.deepEqual(guarded(input), input);
});

test("the women's value copied from a load is dropped when loads already hold it", () => {
  const out = guarded(movement({ rawName: "Thrusters 40/30", name: "thruster", targetValue: 12, targetValueWomen: 30, loads: [rxLoad(40, 30)] }));
  assert.equal(out.targetValueWomen, 0);
  assert.equal(out.targetValue, 12);
});

test("a women's rep count that differs from the load stays", () => {
  const input = movement({ rawName: "Thrusters 40/30", name: "thruster", targetValue: 12, targetValueWomen: 9, loads: [rxLoad(40, 30)] });
  assert.deepEqual(guarded(input), input);
});

test("a pair written before the name is never treated as a copy of the load", () => {
  const input = movement({ rawName: "15/12 Wall Balls", name: "wall ball", targetValue: 15, targetValueWomen: 12, loads: [rxLoad(9, 12)] });
  assert.deepEqual(guarded(input), input);
});

test("calorie split stays when a load next to it shares the women's value", () => {
  const input = movement({ rawName: "Echo Bike 15/12", name: "echo bike", targetUnit: "calories", targetValue: 15, targetValueWomen: 12, loads: [rxLoad(20, 12)] });
  assert.equal(guarded(input).targetValueWomen, 12);
});

test("every section of a board is guarded, not only the first", () => {
  const wallBalls = () => movement({ rawName: "Wall Balls 9/6", name: "wall ball", targetValue: 9, targetValueWomen: 6 });
  const out = withLoadsOutOfReps(board([section({ movements: [wallBalls()] }), section({ kind: "strength", movements: [wallBalls()] })]));
  for (const s of out.sections) assert.deepEqual(s.movements[0].loads, [rxLoad(9, 6)]);
});

test("a section without movements does not throw in the load guard", () => {
  const s = section();
  delete s.movements;
  assert.doesNotThrow(() => withLoadsOutOfReps(board([s])));
});

test("the load guard does not mutate its input and is idempotent", () => {
  const input = board([section({ movements: [movement({ rawName: "Wall Balls 9/6", name: "wall ball", targetValue: 9, targetValueWomen: 6 })] })]);
  const snapshot = structuredClone(input);
  const once = withLoadsOutOfReps(input);
  assert.deepEqual(input, snapshot);
  assert.deepEqual(withLoadsOutOfReps(once), once);
});

// --- withLadderInItsField ---

/** A block with two movements that carry no numbers, so a ladder may speak for them. */
const ladderBlock = (overrides) =>
  section({
    format: "amrap",
    timeCapMin: 10,
    movements: [movement({ name: "pull-up" }), movement({ name: "air squat" })],
    ...overrides,
  });

const laddered = (overrides) => withLadderInItsField(board([ladderBlock(overrides)])).sections[0];

test("1-2-3-4-5-6-… in the notes becomes an open ladder and leaves the notes", () => {
  const out = laddered({ notes: "1-2-3-4-5-6-…" });
  assert.deepEqual(out.repScheme, [1, 2, 3, 4, 5, 6]);
  assert.equal(out.repSchemeContinues, true);
  assert.equal(out.roundCount, 0);
  assert.equal(out.notes, "");
});

test("an open ladder with spaces, en dashes and three dots is found", () => {
  const out = laddered({ notes: "2 – 4 – 6 ..." });
  assert.deepEqual(out.repScheme, [2, 4, 6]);
  assert.equal(out.repSchemeContinues, true);
});

test("an open ladder written 1-2-3-4-5-6- … with a dash before the ellipsis is found", () => {
  const out = laddered({ notes: "1-2-3-4-5-6- …" });
  assert.deepEqual(out.repScheme, [1, 2, 3, 4, 5, 6]);
});

test("a ladder the reader already put in repScheme is kept and its quote leaves the notes", () => {
  const out = laddered({ repScheme: [1, 2, 3], repSchemeContinues: true, notes: "1-2-3-…" });
  assert.deepEqual(out.repScheme, [1, 2, 3]);
  assert.equal(out.notes, "");
});

test("a ladder in notes is ignored when a movement already has its own number", () => {
  const s = ladderBlock({ notes: "1-2-3-4-…", movements: [movement({ name: "pull-up", targetValue: 5 }), movement({ name: "air squat" })] });
  const out = withLadderInItsField(board([s])).sections[0];
  assert.deepEqual(out.repScheme, []);
  assert.equal(out.notes, "1-2-3-4-…");
});

test("a ladder in notes is ignored when a movement has sets", () => {
  const set = { value: 5, unit: "reps", load: 0, loadUnit: "kg", maxEffort: false };
  const s = ladderBlock({ notes: "1-2-3-4-…", movements: [movement({ name: "squat", sets: [set] })] });
  assert.deepEqual(withLadderInItsField(board([s])).sections[0].repScheme, []);
});

test("a ladder in notes does not replace a repScheme that is already filled", () => {
  const out = laddered({ repScheme: [21, 15, 9], notes: "1-2-3-4-…" });
  assert.deepEqual(out.repScheme, [21, 15, 9]);
  assert.equal(out.repSchemeContinues, false);
});

test("a block without movements gets no ladder from its notes", () => {
  const out = withLadderInItsField(board([section({ notes: "1-2-3-4-…" })])).sections[0];
  assert.deepEqual(out.repScheme, []);
});

test("10-9-8 ... 3-2-1 is a closed countdown and does not become an open ladder", () => {
  const out = laddered({ notes: "10-9-8 ... 3-2-1" });
  assert.equal(out.repSchemeContinues, false);
  assert.deepEqual(out.repScheme, []);
});

test("a note like 'scale 3-5 ... reps' is not a ladder", () => {
  const out = laddered({ notes: "scale 3-5 ... reps" });
  assert.equal(out.repSchemeContinues, false);
  assert.deepEqual(out.repScheme, []);
});

test("1-2-3 etc is an open ladder", () => {
  const out = laddered({ notes: "1-2-3 etc" });
  assert.deepEqual(out.repScheme, [1, 2, 3]);
  assert.equal(out.repSchemeContinues, true);
});

test("2-4-6 itd. is an open ladder", () => {
  const out = laddered({ notes: "2-4-6 itd." });
  assert.deepEqual(out.repScheme, [2, 4, 6]);
  assert.equal(out.repSchemeContinues, true);
});

test("1-2-3 +1 every round is an open ladder", () => {
  const out = laddered({ notes: "1-2-3 +1 every round" });
  assert.deepEqual(out.repScheme, [1, 2, 3]);
  assert.equal(out.repSchemeContinues, true);
});

// --- withHeavySingleAsLoad ---

/** A strength block with one movement and the given sets. */
const strengthWith = (sets, notes = "") =>
  board([section({ kind: "strength", notes, movements: [movement({ name: "clean and jerk", sets })] })]);

/** One set as the strict schema delivers it. */
const set = (overrides) => ({ value: 0, unit: "reps", load: 0, loadUnit: "none", maxEffort: false, ...overrides });

test("build to 1RM read as one max set of 1 becomes a plain set of 1", () => {
  const out = withHeavySingleAsLoad(strengthWith([set({ value: 1, maxEffort: true })])).sections[0].movements[0];
  assert.deepEqual(out.sets, [set({ value: 1 })]);
  assert.equal(out.maxEffort, false);
});

test("one max set of 0 under a 1-rep max note becomes a plain set of 1", () => {
  const out = withHeavySingleAsLoad(strengthWith([set({ maxEffort: true })], "Build to 1-rep max.")).sections[0].movements[0];
  assert.deepEqual(out.sets, [set({ value: 1 })]);
});

test("one max set of 0 without a 1-rep max note stays max reps", () => {
  const sets = [set({ maxEffort: true })];
  assert.deepEqual(withHeavySingleAsLoad(strengthWith(sets, "Max reps.")).sections[0].movements[0].sets, sets);
});

test("three max sets stay max effort", () => {
  const sets = [set({ maxEffort: true }), set({ maxEffort: true }), set({ maxEffort: true })];
  assert.deepEqual(withHeavySingleAsLoad(strengthWith(sets)).sections[0].movements[0].sets, sets);
});

test("a heavy single before written sets is left as written", () => {
  const sets = [set({ value: 1, maxEffort: true }), set({ value: 3, load: 80, loadUnit: "kg" })];
  assert.deepEqual(withHeavySingleAsLoad(strengthWith(sets)).sections[0].movements[0].sets, sets);
});

// --- withLineCountsOutOfLadder ---

/** A forTime block whose movements carry no numbers, under the given ladder. */
const forTimeBlock = (names, repScheme) =>
  section({ format: "forTime", timeCapMin: 12, repScheme, movements: names.map((name) => movement({ name })) });

test("per-line counts folded into a 21-21-15-15-9-9 ladder go back to their lines", () => {
  const names = ["hang clean", "pull-ups", "hang clean", "chest-to-bar pull-ups", "hang clean", "pull-ups"];
  const out = withLineCountsOutOfLadder(board([forTimeBlock(names, [21, 21, 15, 15, 9, 9])])).sections[0];
  assert.deepEqual(out.repScheme, []);
  assert.equal(out.roundCount, 1);
  assert.deepEqual(out.movements.map((m) => m.targetValue), [21, 21, 15, 15, 9, 9]);
  assert.deepEqual(out.movements.map((m) => m.name), names);
});

test("a real 21-15-9 ladder over two movements stays a ladder", () => {
  const fran = forTimeBlock(["thrusters", "pull-ups"], [21, 15, 9]);
  assert.deepEqual(withLineCountsOutOfLadder(board([fran])).sections[0], fran);
});

test("a rung per movement without a repeated movement stays a ladder", () => {
  const chipper = forTimeBlock(["thrusters", "pull-ups", "burpees"], [21, 15, 9]);
  assert.deepEqual(withLineCountsOutOfLadder(board([chipper])).sections[0], chipper);
});

test("a ladder copied from per-line counts the reader also kept is dropped", () => {
  const names = ["hang squat clean", "pull-ups", "hang squat clean", "chest-to-bar pull-ups", "hang squat clean", "pull-ups"];
  const counts = [21, 21, 15, 15, 9, 9];
  const both = section({
    format: "forTime",
    repScheme: counts,
    movements: names.map((name, index) => movement({ name, targetValue: counts[index] })),
  });
  const out = withLineCountsOutOfLadder(board([both])).sections[0];
  assert.deepEqual(out.repScheme, []);
  assert.equal(out.roundCount, 1);
  assert.deepEqual(out.movements.map((m) => m.targetValue), counts);
});

test("a copied ladder is dropped even when an Rx+ variant sits apart with no count", () => {
  const names = ["hang squat clean", "pull-ups", "hang squat clean", "chest-to-bar pull-ups", "hang squat clean", "pull-ups"];
  const counts = [21, 21, 15, 15, 9, 9];
  const movements = [...names.map((name, index) => movement({ name, targetValue: counts[index] })), movement({ name: "bar muscle-ups" })];
  const out = withLineCountsOutOfLadder(board([section({ format: "forTime", repScheme: counts, movements })])).sections[0];
  assert.deepEqual(out.repScheme, []);
  assert.equal(out.roundCount, 1);
  assert.deepEqual(out.movements.map((m) => m.targetValue), [...counts, 0]);
});

test("a real ladder stays when every movement also carries the first rung", () => {
  const both = section({
    format: "forTime",
    repScheme: [21, 15, 9],
    movements: [movement({ name: "thrusters", targetValue: 21 }), movement({ name: "pull-ups", targetValue: 21 })],
  });
  assert.deepEqual(withLineCountsOutOfLadder(board([both])).sections[0], both);
});

test("a ladder stays when a movement's own count differs from its rung", () => {
  const names = ["pull-ups", "pull-ups"];
  const mixed = section({
    format: "forTime",
    repScheme: [10, 10],
    movements: [movement({ name: names[0], targetValue: 5 }), movement({ name: names[1] })],
  });
  assert.deepEqual(withLineCountsOutOfLadder(board([mixed])).sections[0], mixed);
});

test("a real 21-15-9 ladder over a list that repeats a movement stays a ladder", () => {
  const alternating = forTimeBlock(["thrusters", "pull-ups", "thrusters"], [21, 15, 9]);
  assert.deepEqual(withLineCountsOutOfLadder(board([alternating])).sections[0], alternating);
});

test("a block with a round count is never turned into line counts", () => {
  const rounds = { ...forTimeBlock(["pull-ups", "pull-ups"], [10, 10]), roundCount: 3 };
  assert.deepEqual(withLineCountsOutOfLadder(board([rounds])).sections[0], rounds);
});

test("an open ladder is never turned into line counts", () => {
  const open = { ...forTimeBlock(["pull-ups", "pull-ups"], [1, 2]), repSchemeContinues: true };
  assert.deepEqual(withLineCountsOutOfLadder(board([open])).sections[0], open);
});

test("a note about rest survives next to an open ladder 1-2-3", () => {
  const out = laddered({ repScheme: [1, 2, 3], repSchemeContinues: true, notes: "Rest 1-2 min between rounds" });
  assert.equal(out.notes, "Rest 1-2 min between rounds");
});

test("a scaling note survives when the ladder quote is dropped", () => {
  const out = laddered({ notes: "1-2-3-4-… ; scale pull-ups to ring rows" });
  assert.deepEqual(out.repScheme, [1, 2, 3, 4]);
  assert.match(out.notes, /scale pull-ups to ring rows/);
  assert.doesNotMatch(out.notes, /1-2-3-4/);
});

test("an unrelated note survives a ladder that is not quoted in it", () => {
  const out = laddered({ repScheme: [3, 6, 9], repSchemeContinues: true, notes: "Stop at the whistle" });
  assert.equal(out.notes, "Stop at the whistle");
});

check("a ladder found in the notes of an EMOM keeps the roundCount the board wrote", "M-B6 (server twin): the ladder rule zeroes roundCount", () => {
  const out = laddered({ format: "emom", everySec: 60, roundCount: 10, notes: "3-5-7 ..." });
  assert.deepEqual(out.repScheme, [3, 5, 7]);
  assert.equal(out.roundCount, 10);
});

test("a closed ladder is never touched", () => {
  const input = ladderBlock({ repScheme: [21, 15, 9], notes: "21-15-9 as written" });
  assert.deepEqual(withLadderInItsField(board([input])).sections[0], input);
});

test("the ladder guard does not mutate its input and is idempotent", () => {
  const input = board([ladderBlock({ notes: "1-2-3-4-…" })]);
  const snapshot = structuredClone(input);
  const once = withLadderInItsField(input);
  assert.deepEqual(input, snapshot);
  assert.deepEqual(withLadderInItsField(once), once);
});

// --- withSideBlocksComplete ---

const side = (overrides) => section({ kind: "warmup", format: "none", ...overrides });
const sideOut = (overrides) => withSideBlocksComplete(board([side(overrides)])).sections[0];

test("a warm-up with a format but no movements becomes plain text", () => {
  const out = sideOut({ format: "amrap", timeCapMin: 5, text: "5 min easy" });
  assert.equal(out.format, "none");
  assert.equal(out.text, "5 min easy");
});

test("a warm-up with a format and movements is left alone", () => {
  const input = side({ format: "amrap", timeCapMin: 5, movements: [movement({ name: "air squat", targetValue: 10 })] });
  assert.deepEqual(withSideBlocksComplete(board([input])).sections[0], input);
});

test("a section that is not a warm-up or cool-down is left alone", () => {
  const input = section({ kind: "conditioning", format: "none", movements: [movement({ name: "air squat", targetValue: 10 })] });
  assert.deepEqual(withSideBlocksComplete(board([input])).sections[0], input);
});

test("a warm-up of plain rep movements with no format becomes text lines", () => {
  const out = sideOut({ text: "Warm-up", movements: [movement({ rawName: "Air Squats", targetValue: 10 }), movement({ name: "arm circles", targetValue: 20 })] });
  assert.equal(out.format, "none");
  assert.deepEqual(out.movements, []);
  assert.equal(out.text, "Warm-up\n10 reps Air Squats\n20 reps arm circles");
});

test("a movement without a number becomes a text line with no amount", () => {
  const out = sideOut({ movements: [movement({ name: "hip openers" })] });
  assert.equal(out.text, "hip openers");
});

test("a lone distance piece becomes a forTime block", () => {
  const out = sideOut({ movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] });
  assert.equal(out.format, "forTime");
  assert.equal(out.movements.length, 1);
  assert.equal(out.movements[0].targetValue, 400);
});

test("a lone calorie piece becomes a forTime block", () => {
  const out = sideOut({ movements: [movement({ name: "rowing", targetValue: 20, targetUnit: "calories" })] });
  assert.equal(out.format, "forTime");
});

test("a cool-down distance piece becomes a forTime block too", () => {
  const out = withSideBlocksComplete(board([side({ kind: "cooldown", movements: [movement({ name: "running", targetValue: 800, targetUnit: "meters" })] })])).sections[0];
  assert.equal(out.format, "forTime");
});

const capOf = (piece) => sideOut({ movements: [movement({ name: "piece", ...piece })] }).timeCapMin;

test("an invented easy cap is positive and at least 3 min", () => {
  for (const piece of [{ targetValue: 100, targetUnit: "meters" }, { targetValue: 4, targetUnit: "calories" }, { targetValue: 400, targetUnit: "meters" }]) {
    assert.ok(capOf(piece) >= 3, JSON.stringify(piece));
  }
});

test("an invented easy cap grows with the distance and with the calories", () => {
  assert.ok(capOf({ targetValue: 2, targetUnit: "km" }) > capOf({ targetValue: 400, targetUnit: "meters" }));
  assert.ok(capOf({ targetValue: 2000, targetUnit: "meters" }) === capOf({ targetValue: 2, targetUnit: "km" }));
  assert.ok(capOf({ targetValue: 40, targetUnit: "calories" }) > capOf({ targetValue: 10, targetUnit: "calories" }));
});

test("a cap the board wrote is kept", () => {
  const out = sideOut({ timeCapMin: 7, movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] });
  assert.equal(out.timeCapMin, 7);
});

test("only the first distance piece stays a movement and the next goes into the text", () => {
  const out = sideOut({
    movements: [
      movement({ rawName: "Run", name: "running", targetValue: 400, targetUnit: "meters" }),
      movement({ rawName: "Row", name: "rowing", targetValue: 500, targetUnit: "meters" }),
      movement({ rawName: "Echo Bike", name: "echo bike", targetValue: 15, targetUnit: "calories" }),
    ],
  });
  assert.equal(out.movements.length, 1);
  assert.equal(out.movements[0].rawName, "Run");
  assert.equal(out.text, "500 meters Row\n15 calories Echo Bike");
});

test("a lap count is text, not a distance piece", () => {
  const out = sideOut({ movements: [movement({ rawName: "Jog", targetValue: 4, targetUnit: "laps" })] });
  assert.equal(out.format, "none");
  assert.deepEqual(out.movements, []);
  assert.equal(out.text, "4 laps Jog");
});

test("seconds and minutes are text, not a distance piece", () => {
  const out = sideOut({
    movements: [movement({ rawName: "Plank", targetValue: 60, targetUnit: "seconds" }), movement({ rawName: "Jog", targetValue: 5, targetUnit: "minutes" })],
  });
  assert.equal(out.format, "none");
  assert.equal(out.text, "60 seconds Plank\n5 minutes Jog");
});

test("a distance piece among rep movements keeps the piece and writes the rest as text", () => {
  const out = sideOut({
    text: "Easy start",
    movements: [movement({ name: "air squat", targetValue: 10 }), movement({ name: "running", targetValue: 400, targetUnit: "meters" })],
  });
  assert.equal(out.format, "forTime");
  assert.deepEqual(out.movements.map((m) => m.name), ["running"]);
  assert.equal(out.text, "Easy start\n10 reps air squat");
});

test("a distance warm-up keeps the rounds the board wrote", () => {
  const out = sideOut({ roundCount: 3, movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] });
  assert.equal(out.roundCount, 3);
});

test("an easy cap the guard invented is flagged as uncertain", () => {
  const out = sideOut({ movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] });
  assert.ok(out.uncertain.includes("timeCapMin"));
});

test("a tabata warm-up without rounds does not stay an incomplete block", () => {
  const input = side({ format: "tabata", workSec: 20, restSec: 10, movements: [movement({ name: "air squat" })] });
  const out = withSideBlocksComplete(board([input])).sections[0];
  const complete = out.format === "none" || out.roundCount > 0 || out.timeCapMin > 0;
  assert.ok(complete);
});

test("a warm-up with an invented distance cap names the cap as uncertain even when the model listed other fields", () => {
  const out = sideOut({ uncertain: ["rawName"], movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] });
  assert.ok(out.uncertain.includes("timeCapMin") && out.uncertain.includes("rawName"));
});

test("a tabata warm-up with rounds is left alone", () => {
  const input = side({ format: "tabata", workSec: 20, restSec: 10, roundCount: 8, movements: [movement({ name: "air squat" })] });
  assert.deepEqual(withSideBlocksComplete(board([input])).sections[0], input);
});

test("a warm-up with format none and no movements is returned as it is", () => {
  const input = side({ text: "Just move" });
  assert.deepEqual(withSideBlocksComplete(board([input])).sections[0], input);
});

check("a side section that has no movements key does not throw", "G-14: older boards without movements crash the guard", () => {
  const s = side({ format: "amrap" });
  delete s.movements;
  assert.doesNotThrow(() => withSideBlocksComplete(board([s])));
});

test("the side guard does not mutate its input and is idempotent", () => {
  const input = board([side({ movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] })]);
  const snapshot = structuredClone(input);
  const once = withSideBlocksComplete(input);
  assert.deepEqual(input, snapshot);
  assert.deepEqual(withSideBlocksComplete(once), once);
});

// --- boardForForm ---

const formed = (overrides, version) => boardForForm(board([overrides]), version).sections[0];
const warmupBlock = (overrides) =>
  side({
    format: "amrap",
    timeCapMin: 5,
    movements: [movement({ rawName: "Air Squats", targetValue: 10 }), movement({ name: "running", targetValue: 200, targetUnit: "meters" })],
    ...overrides,
  });

test("the newest form is returned untouched", () => {
  const input = board([warmupBlock()]);
  assert.equal(boardForForm(input, CURRENT_FORM), input);
});

test("a form newer than the current one is returned untouched", () => {
  const input = board([warmupBlock()]);
  assert.equal(boardForForm(input, CURRENT_FORM + 3), input);
});

test("form 3 writes a warm-up block into the text and clears its format and movements", () => {
  const out = formed(warmupBlock(), 3);
  assert.equal(out.format, "none");
  assert.deepEqual(out.movements, []);
  assert.equal(out.text, "AMRAP 5 min\n10 reps Air Squats\n200 meters running");
});

test("form 3 puts a warm-up block after its text", () => {
  const out = formed(warmupBlock({ text: "Warm-up" }), 3);
  assert.equal(out.text, "Warm-up\nAMRAP 5 min\n10 reps Air Squats\n200 meters running");
});

test("form 3 puts a cool-down block before its text", () => {
  const out = formed(warmupBlock({ kind: "cooldown", text: "Stretch after" }), 3);
  assert.equal(out.text, "AMRAP 5 min\n10 reps Air Squats\n200 meters running\nStretch after");
});

test("form 3 names rounds, work and rest, cadence, cap and ladder in the block head", () => {
  const out = formed(
    side({ format: "tabata", roundCount: 8, workSec: 20, restSec: 10, everySec: 60, timeCapMin: 4, repScheme: [3, 2, 1], movements: [movement({ name: "air squat" })] }),
    3
  );
  const head = out.text.split("\n")[0];
  for (const part of ["Tabata", "8 rounds", "20/10", "every 60", "4 min", "3-2-1"]) assert.ok(head.includes(part), `head lacks "${part}": ${head}`);
});

const FORMAT_NAMES = [
  ["forTime", "For Time"],
  ["amrap", "AMRAP"],
  ["emom", "EMOM"],
  ["deathBy", "Death By"],
  ["tabata", "Tabata"],
  ["intervals", "Intervals"],
  ["roundsUntimed", "Rounds"],
  ["maxEffort", "Max effort"],
];
for (const [format, word] of FORMAT_NAMES) {
  test(`form 3 writes the format ${format} as "${word}"`, () => {
    const out = formed(side({ format, movements: [movement({ name: "air squat" })] }), 3);
    assert.equal(out.text.split("\n")[0], word);
  });
}

test("form 3 leaves a warm-up that is already plain text alone", () => {
  const input = side({ text: "Jog and stretch" });
  assert.deepEqual(formed(input, 3), { ...input, repSchemeContinues: false, runBeforeEachMeters: 0 });
});

test("form 3 leaves a conditioning block with its format and movements", () => {
  const input = section({ format: "amrap", timeCapMin: 10, movements: [movement({ name: "burpee", targetValue: 5 })] });
  const out = formed(input, 3);
  assert.equal(out.format, "amrap");
  assert.equal(out.movements.length, 1);
});

test("form 2 puts an open ladder back into the notes as text", () => {
  const out = formed(ladderBlock({ repScheme: [1, 2, 3], repSchemeContinues: true }), 2);
  assert.deepEqual(out.repScheme, []);
  assert.equal(out.notes, "Ladder 1-2-3-…");
  assert.equal(out.repSchemeContinues, false);
});

test("form 2 puts the ladder note in front of the notes the block had", () => {
  const out = formed(ladderBlock({ repScheme: [2, 4, 6], repSchemeContinues: true, notes: "Rest 1 min" }), 2);
  assert.equal(out.notes, "Ladder 2-4-6-…; Rest 1 min");
});

test("form 2 leaves a closed ladder in repScheme", () => {
  const out = formed(ladderBlock({ repScheme: [21, 15, 9] }), 2);
  assert.deepEqual(out.repScheme, [21, 15, 9]);
  assert.equal(out.repSchemeContinues, false);
});

test("form 3 keeps an open ladder as the form reads it", () => {
  const out = formed(ladderBlock({ repScheme: [1, 2, 3], repSchemeContinues: true }), 3);
  assert.deepEqual(out.repScheme, [1, 2, 3]);
  assert.equal(out.repSchemeContinues, true);
});

test("form 1 writes the run before every station and clears the field", () => {
  const out = formed(
    section({ runBeforeEachMeters: 1000, movements: [movement({ name: "wall ball", targetValue: 20 }), movement({ name: "burpee", targetValue: 10 })] }),
    1
  );
  assert.deepEqual(out.movements.map((m) => m.name), ["running", "wall ball", "running", "burpee"]);
  assert.equal(out.movements[0].targetValue, 1000);
  assert.equal(out.movements[0].targetUnit, "meters");
  assert.equal(out.runBeforeEachMeters, 0);
});

test("form 2 keeps the run as a field the form reads", () => {
  const out = formed(section({ runBeforeEachMeters: 1000, movements: [movement({ name: "wall ball", targetValue: 20 })] }), 2);
  assert.equal(out.runBeforeEachMeters, 1000);
  assert.equal(out.movements.length, 1);
});

test("form 1 with no run before stations leaves the movements alone", () => {
  const out = formed(section({ movements: [movement({ name: "wall ball", targetValue: 20 })] }), 1);
  assert.equal(out.movements.length, 1);
});

test("form 1 applies every step: side block as text, ladder as note, run before stations", () => {
  const input = board([
    warmupBlock(),
    ladderBlock({ repScheme: [1, 2, 3], repSchemeContinues: true }),
    section({ runBeforeEachMeters: 400, movements: [movement({ name: "wall ball", targetValue: 20 })] }),
  ]);
  const out = boardForForm(input, 1);
  assert.equal(out.sections[0].format, "none");
  assert.equal(out.sections[1].notes, "Ladder 1-2-3-…");
  assert.equal(out.sections[2].movements.length, 2);
});

test("a board for an older form does not mutate its input", () => {
  const input = board([warmupBlock(), ladderBlock({ repScheme: [1, 2, 3], repSchemeContinues: true }), section({ runBeforeEachMeters: 400, movements: [movement({ name: "wall ball", targetValue: 20 })] })]);
  const snapshot = structuredClone(input);
  boardForForm(input, 1);
  assert.deepEqual(input, snapshot);
});

test("a form 1 run keeps its women's value empty and its movement shape complete", () => {
  const out = formed(section({ runBeforeEachMeters: 400, movements: [movement({ name: "wall ball", targetValue: 20 })] }), 1);
  assert.deepEqual(Object.keys(out.movements[0]).sort(), Object.keys(movement()).sort());
  assert.equal(out.movements[0].targetValueWomen, 0);
});

// --- a malformed reply must not throw inside the function ---

const GUARDS = [
  ["withLoadsOutOfReps", withLoadsOutOfReps],
  ["withLadderInItsField", withLadderInItsField],
  ["withSideBlocksComplete", withSideBlocksComplete],
  ["boardForForm (form 1)", (b) => boardForForm(b, 1)],
];

const MALFORMED = [
  ["no sections", board([])],
  ["a section without movements", board([(() => { const s = section({ notes: "1-2-3-…" }); delete s.movements; return s; })()])],
  ["movements null", board([section({ movements: null })])],
  ["notes undefined", board([section({ notes: undefined, movements: [movement({ name: "air squat" })] })])],
  ["a warm-up without movements", board([(() => { const s = section({ kind: "warmup", format: "amrap" }); delete s.movements; return s; })()])],
];

/** Guard and shape pairs that throw today. */
const THROWS_TODAY = new Set([
  "withLadderInItsField|a section without movements",
  "withSideBlocksComplete|a warm-up without movements",
  "boardForForm (form 1)|a warm-up without movements",
]);

for (const [guardName, guard] of GUARDS) {
  for (const [shape, input] of MALFORMED) {
    const reason = THROWS_TODAY.has(`${guardName}|${shape}`) ? "G-14: the guard dereferences a missing movements list" : "";
    check(`${guardName} survives ${shape}`, reason, () => assert.doesNotThrow(() => guard(structuredClone(input))));
  }
}

for (const [guardName, guard] of GUARDS) {
  for (const reply of [{}, null]) {
    check(`${guardName} survives a reply of ${JSON.stringify(reply)}`, "G-14: a reply that is not a board throws a TypeError", () => assert.doesNotThrow(() => guard(reply)));
  }
}

// --- approved rework: gear white list, three error shapes, ladder rule, side-block repairs ---

/** The movement as the load guard returns it, with the named rep fields. */
const loadGuarded = (rawName, fields) => guarded(movement({ rawName, name: rawName.toLowerCase(), ...fields }));

for (const word of ["Wall Ball", "KB", "Kettlebell", "DB", "Dumbbell", "Barbell", "BB", "Sandbag", "Sled", "Prowler", "Plate"]) {
  test(`${word} in the name makes a trailing pair a load`, () => {
    const out = loadGuarded(`${word} Work 20/14`, { targetValue: 20, targetValueWomen: 14 });
    assert.deepEqual(out.loads, [rxLoad(20, 14)]);
    assert.equal(out.targetValue, 0);
  });
}

test("gear is matched on word boundaries: 'Thrower' and 'Dbl' are not gear", () => {
  for (const rawName of ["Thrower 20/14", "Dbl Unders 20/14"]) {
    const input = movement({ rawName, name: rawName.toLowerCase(), targetValue: 20, targetValueWomen: 14 });
    assert.deepEqual(guarded(input), input);
  }
});

for (const rawName of ["Box Jump Dumbbell 24/20", "KB Step-Up 24/16", "DB Step Over 22,5/15", "Dumbbell Jump 20/15", "Plate Plank 20/15", "KB Hold 24/16", "Dead Hang Sandbag 20/15", "Sit-up Ball 20/15", "Sandbag Carry 40/30", "Sled Crawl 40/30"]) {
  test(`${rawName}: a height or hold never becomes a load, even with gear`, () => {
    const [men, women] = rawName.match(/(\d+(?:,\d+)?)\/(\d+)/).slice(1).map((n) => Number(n.replace(",", ".")));
    const input = movement({ rawName, name: rawName.toLowerCase(), targetValue: men, targetValueWomen: women });
    assert.deepEqual(guarded(input), input);
  });
}

test("gear does not turn calories, metres or seconds into loads", () => {
  for (const unit of ["calories", "meters", "seconds", "km", "minutes"]) {
    const input = movement({ rawName: "Sled Push 40/30", name: "sled push", targetUnit: unit, targetValue: 40, targetValueWomen: 30 });
    assert.deepEqual(guarded(input), input, unit);
  }
});

test("shape (a): men's value copied, women's missing, loads empty", () => {
  const out = loadGuarded("Wall Balls 9/6", { targetValue: 9, targetValueWomen: 0 });
  assert.deepEqual([out.targetValue, out.targetValueWomen, out.loads], [0, 0, [rxLoad(9, 6)]]);
});

test("shape (b): a ladder block keeps targetValue 0 and loses the women's copy", () => {
  const out = loadGuarded("Wall Balls 9/6", { targetValue: 0, targetValueWomen: 6 });
  assert.deepEqual([out.targetValue, out.targetValueWomen, out.loads], [0, 0, [rxLoad(9, 6)]]);
});

test("shape (c): the rep count is kept when only the women's value is copied", () => {
  const out = loadGuarded("DB Snatch @ 22,5/15", { targetValue: 12, targetValueWomen: 15 });
  assert.deepEqual([out.targetValue, out.targetValueWomen, out.loads], [12, 0, [rxLoad(22.5, 15)]]);
});

test("a rep pair on a non-gear movement stays reps", () => {
  const input = movement({ rawName: "Pull-ups 15/10", name: "pull-up", targetValue: 15, targetValueWomen: 10 });
  assert.deepEqual(guarded(input), input);
});

test("a leading pair stays reps on gear", () => {
  const input = movement({ rawName: "21/15 Wall Balls", name: "wall ball", targetValue: 21, targetValueWomen: 15 });
  assert.deepEqual(guarded(input), input);
});

test("existing loads: the women's copy on a calorie row is never dropped", () => {
  const input = movement({ rawName: "Sled Push 20/12", name: "sled push", targetUnit: "meters", targetValue: 20, targetValueWomen: 12, loads: [rxLoad(40, 12)] });
  assert.deepEqual(guarded(input), input);
});

const ladderNotes = (notes, ladder = {}) => laddered({ notes, ...ladder });

for (const notes of ["10-9-8 ... 3-2-1", "3-5 ...", "1-3-2 ...", "1-2-2-3 ..."]) {
  test(`'${notes}' is not an open ladder`, () => {
    const out = ladderNotes(notes);
    assert.deepEqual(out.repScheme, []);
    assert.equal(out.repSchemeContinues, false);
  });
}

for (const [notes, rungs] of [["1-2-3 itd.", [1, 2, 3]], ["1-2-3 etc", [1, 2, 3]], ["1-2-3 etc.", [1, 2, 3]], ["2-4-6 itd.", [2, 4, 6]], ["1-2-3 +1 every round", [1, 2, 3]], ["1-2-3 +1 per round", [1, 2, 3]], ["1-2-4-7 ...", [1, 2, 4, 7]]]) {
  test(`'${notes}' is an open ladder and its quote leaves the notes`, () => {
    const out = ladderNotes(notes);
    assert.deepEqual(out.repScheme, rungs);
    assert.equal(out.repSchemeContinues, true);
    assert.equal(out.notes, "");
  });
}

test("a rest note survives next to a ladder found in the same notes", () => {
  const out = ladderNotes("1-2-3 itd.; Rest 1-2 min between rounds");
  assert.deepEqual(out.repScheme, [1, 2, 3]);
  assert.equal(out.notes, "Rest 1-2 min between rounds");
});

test("only the quoted ladder is cut when text sits on both sides", () => {
  const out = ladderNotes("Scale as needed 1-2-3-… and finish at the whistle");
  assert.equal(out.notes, "Scale as needed and finish at the whistle");
});

test("a note with an unquoted '1-2 min' is untouched by a ladder 1-2-3 in repScheme", () => {
  const out = ladderNotes("Rest 1-2 min", { repScheme: [1, 2, 3], repSchemeContinues: true });
  assert.equal(out.notes, "Rest 1-2 min");
});

test("a distance warm-up with an invented cap lists timeCapMin once and keeps other uncertain fields", () => {
  const piece = movement({ name: "running", targetValue: 400, targetUnit: "meters" });
  const once = sideOut({ uncertain: ["timeCapMin"], movements: [piece] });
  assert.deepEqual(once.uncertain, ["timeCapMin"]);
  const kept = sideOut({ timeCapMin: 7, uncertain: ["x"], movements: [piece] });
  assert.deepEqual(kept.uncertain, ["x"]);
});

test("the invented cap values are unchanged by the uncertain flag", () => {
  assert.equal(capOf({ targetValue: 400, targetUnit: "meters" }), 4);
  assert.equal(capOf({ targetValue: 20, targetUnit: "calories" }), 10);
});

test("a tabata cool-down with no rounds and no cap becomes text with its movements folded in", () => {
  const input = side({ kind: "cooldown", format: "tabata", workSec: 20, restSec: 10, text: "Easy", movements: [movement({ name: "air squat", targetValue: 10 })] });
  const out = withSideBlocksComplete(board([input])).sections[0];
  assert.equal(out.format, "none");
  assert.deepEqual(out.movements, []);
  assert.match(out.text, /^Easy\nTabata 20\/10 s\n10 reps air squat$/);
});

test("a tabata with a cap but no rounds is left alone", () => {
  const input = side({ format: "tabata", timeCapMin: 4, workSec: 20, restSec: 10, movements: [movement({ name: "air squat" })] });
  assert.deepEqual(withSideBlocksComplete(board([input])).sections[0], input);
});

test("the side-block guard does not mutate its input", () => {
  const input = board([side({ movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] })]);
  const snapshot = structuredClone(input);
  withSideBlocksComplete(input);
  assert.deepEqual(input, snapshot);
});

// --- review fixes ---

for (const [rawName, men, women] of [["Wallball 9/6", 9, 6], ["Medball Clean 9/6", 9, 6], ["Dumbell Lunge 22,5/15", 22.5, 15], ["Hantle 22,5/15", 22.5, 15], ["Piłka lekarska 9/6", 9, 6], ["Sztanga martwy ciąg 100/70", 100, 70]]) {
  test(`${rawName}: a spelling or language variant of gear still makes a load`, () => {
    const out = loadGuarded(rawName, { targetValue: men, targetValueWomen: women });
    assert.deepEqual([out.targetValue, out.targetValueWomen, out.loads], [0, 0, [rxLoad(men, women)]]);
  });
}

for (const [rawName, tv, tvW] of [
  ["Sandbag Run 400/200", 400, 200],
  ["Plate Run 400/200", 400, 200],
  ["Row with plate 15/12", 15, 12],
  ["KB Cal Row 15/12", 15, 12],
  ["Cal Row 15/12 kg", 15, 12],
  ["Run 400/200 lb", 400, 200],
  ["Row 24/20 kg", 24, 20],
  ["Bike 15/12 kg", 15, 12],
  ["Wall Balls 20/14 lb to 10/9", 10, 9],
  ["Wall Balls 14/9 @ 10/9", 10, 9],
]) {
  test(`${rawName}: calories, metres and a second pair never become a load`, () => {
    const input = movement({ rawName, name: rawName.toLowerCase(), targetValue: tv, targetValueWomen: tvW });
    assert.deepEqual(guarded(input), input);
  });
}

test("a trailing pair of 150 or more kg is not a load unless it is a sled", () => {
  const input = movement({ rawName: "Barbell 225/155", name: "barbell", targetValue: 225, targetValueWomen: 155 });
  assert.deepEqual(guarded(input), input);
  const sled = loadGuarded("Sled Push 200/150", { targetValue: 200, targetValueWomen: 150 });
  assert.deepEqual(sled.loads, [rxLoad(200, 150)]);
});

test("a rep count written first is restored when the pair was copied into the rep fields", () => {
  const out = loadGuarded("15 Wall Balls 20/14 lb", { targetValue: 20, targetValueWomen: 14 });
  assert.deepEqual([out.targetValue, out.targetValueWomen, out.loads], [15, 0, [rxLoad(20, 14, "lb")]]);
});

test("a dumbbell row stays a load while a cal row does not", () => {
  const out = loadGuarded("DB Row 24/16", { targetValue: 24, targetValueWomen: 16 });
  assert.deepEqual(out.loads, [rxLoad(24, 16)]);
});

test("a two-rung ladder in repScheme leaves a '1-2 min' note alone", () => {
  const out = ladderNotes("Rest 1-2 min between rounds", { repScheme: [1, 2], repSchemeContinues: true });
  assert.equal(out.notes, "Rest 1-2 min between rounds");
});

test("notes with line breaks are left as written when no ladder is quoted", () => {
  const notes = "Scale:\n- RX 40 kg\n\n- Scaled 30 kg";
  const out = ladderNotes(notes, { repScheme: [1, 2, 3], repSchemeContinues: true });
  assert.equal(out.notes, notes);
});

test("line breaks around a quoted ladder survive the cut", () => {
  const out = ladderNotes("Scale:\n- RX 40 kg\n1-2-3 etc\nRest 1-2 min", { repScheme: [1, 2, 3], repSchemeContinues: true });
  assert.equal(out.notes, "Scale:\n- RX 40 kg\n\nRest 1-2 min");
});

test("a ladder is not cut out of the middle of a longer run of rungs", () => {
  const out = ladderNotes("1-2-3-4 etc", { repScheme: [2, 3, 4], repSchemeContinues: true });
  assert.equal(out.notes, "1-2-3-4 etc");
});

test("an open ladder followed by a time cap is found", () => {
  const out = ladderNotes("1-2-3 ... 10 min cap");
  assert.deepEqual(out.repScheme, [1, 2, 3]);
});

test("a distance warm-up with other movements folded into text does not keep a round count for the run alone", () => {
  const out = sideOut({
    roundCount: 3,
    movements: [movement({ rawName: "Run", name: "running", targetValue: 400, targetUnit: "meters" }), movement({ rawName: "Air Squat", targetValue: 10 })],
  });
  assert.equal(out.roundCount, 0);
});

test("a lone distance warm-up keeps its round count", () => {
  const out = sideOut({ roundCount: 3, movements: [movement({ name: "running", targetValue: 400, targetUnit: "meters" })] });
  assert.equal(out.roundCount, 3);
});

test("an empty tabata folded into text keeps printed loads and sets", () => {
  const out = sideOut({
    format: "tabata",
    workSec: 20,
    restSec: 10,
    roundCount: 0,
    timeCapMin: 0,
    movements: [movement({ rawName: "Goblet Squat", loads: [rxLoad(24, 16)], sets: [{ value: 5, unit: "reps", load: 0, loadUnit: "kg", maxEffort: false }] })],
  });
  assert.equal(out.format, "none");
  assert.match(out.text, /Goblet Squat \(24\/16 kg, 5 reps\)/);
});
