// Author: Sebastian Ściuba
"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");

const { guardedProposal, isPlaceholder } = require("../src/refineGuard");
const { knownIssue } = require("./helpers/knownIssue");

// --- builders -------------------------------------------------------------------------------

const movement = (name, targetValue, targetUnit = "reps", extra = {}) => ({
  rawName: name,
  name,
  segment: "round",
  targetValue,
  targetUnit,
  targetValueWomen: 0,
  repRangeMax: 0,
  perSide: false,
  maxEffort: false,
  sets: [],
  loads: [],
  restAfterSetSec: 0,
  alternatives: [],
  complexParts: [],
  ...extra,
});

const section = (kind, name, movements = [], extra = {}) => ({
  label: "",
  format: "none",
  timeCapMin: 0,
  everySec: 0,
  workSec: 0,
  restSec: 0,
  repScheme: [],
  repSchemeContinues: false,
  runBeforeEachMeters: 0,
  text: "",
  movements,
  roundCount: 0,
  restBetweenRoundsSec: 0,
  writtenDurationMin: 0,
  kind,
  name,
  notes: "",
  uncertain: [],
  ...extra,
});

const warmup = (extra = {}) => section("warmup", "Warm-up", [], { text: "5 min easy row", sideBlockFirst: true, ...extra });
const cooldown = (extra = {}) => section("cooldown", "Cool-down", [], { text: "5 min stretching", ...extra });
const strength = () => section("strength", "Back Squat", [movement("back squat", 5)]);
const wodOne = () => section("conditioning", "WOD 1", [movement("cal row", 15, "calories")], { format: "amrap", timeCapMin: 12 });
const wodTwo = () => section("conditioning", "WOD 2", [movement("thrusters", 21)], { format: "forTime", timeCapMin: 8 });

const board = (sections, extra = {}) => ({
  reading: "",
  title: "Monday",
  classTimeCapMin: 0,
  boardKind: "mixed",
  activity: "crossTraining",
  sections,
  ...extra,
});

const clone = (value) => JSON.parse(JSON.stringify(value));
const fullBefore = () => board([warmup(), strength(), wodOne(), wodTwo(), cooldown()]);
const names = (result) => result.proposed.sections.map((s) => s.name);

// --- side-only turns never lose a workout -----------------------------------------------------

test("a side-only turn that comes back without workouts gets every workout block back in order", () => {
  const before = fullBefore();
  const editedWarmup = warmup({ text: "3 min row, 10 air squats" });
  const requests = [{ kind: "warmup", request: "make it shorter" }];
  const result = guardedProposal({ before, proposed: board([editedWarmup]), requests, changes: [] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "WOD 1", "WOD 2", "Cool-down"]);
  assert.deepEqual(result.requests, requests);
});

test("an empty proposal with a builder request gets the whole plan back", () => {
  const before = fullBefore();
  const requests = [{ kind: "cooldown", request: "add a stretch" }];
  const result = guardedProposal({ before, proposed: board([]), requests, changes: [] });
  assert.deepEqual(result.proposed.sections, before.sections);
});

test("an empty proposal without requests is no proposal because the plan is restored unchanged", () => {
  const result = guardedProposal({ before: fullBefore(), proposed: board([]), requests: [], changes: [] });
  assert.equal(result.proposed, undefined);
  assert.deepEqual(result.requests, []);
});

test("a side-only turn restores the untouched sides next to the workouts", () => {
  const before = fullBefore();
  const result = guardedProposal({
    before,
    proposed: board([cooldown()]),
    requests: [{ kind: "cooldown", request: "longer" }],
    changes: [],
  });
  assert.deepEqual(result.proposed.sections, before.sections);
});

// --- a lost block returns -----------------------------------------------------------------------

test("a workout block lost during a builder turn returns at its old index", () => {
  const before = fullBefore();
  const proposed = board([warmup(), strength(), wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [{ kind: "warmup", request: "x" }], changes: [] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "WOD 1", "WOD 2", "Cool-down"]);
});

test("a lost first workout returns right after the warm-up", () => {
  const before = fullBefore();
  const proposed = board([warmup(), wodOne(), wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [{ kind: "cooldown", request: "x" }], changes: [] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "WOD 1", "WOD 2", "Cool-down"]);
});

test("a lost last workout returns before the cool-down", () => {
  const before = fullBefore();
  const proposed = board([warmup(), strength(), wodOne(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [{ kind: "cooldown", request: "x" }], changes: [] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "WOD 1", "WOD 2", "Cool-down"]);
});

test("a renamed block is not duplicated when the block count is unchanged", () => {
  const before = fullBefore();
  const renamed = { ...wodOne(), name: "Engine" };
  const proposed = board([warmup(), strength(), renamed, wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [{ kind: "warmup", request: "x" }], changes: [] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "Engine", "WOD 2", "Cool-down"]);
});

test("blocks with the same name and kind are told apart by count, the lost twin returns", () => {
  const twinA = section("conditioning", "WOD", [movement("thrusters", 21)]);
  const twinB = section("conditioning", "WOD", [movement("burpees", 15)]);
  const before = board([warmup(), twinA, twinB, cooldown()]);
  const proposed = board([warmup(), twinA, cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [{ kind: "warmup", request: "x" }], changes: [] });
  assert.deepEqual(result.proposed.sections, before.sections);
});

test("twins that both survive are neither duplicated nor reordered", () => {
  const twinA = section("conditioning", "WOD", [movement("thrusters", 21)]);
  const twinB = section("conditioning", "WOD", [movement("burpees", 15)]);
  const before = board([warmup(), twinA, twinB, cooldown()]);
  const result = guardedProposal({ before, proposed: clone(before), requests: [{ kind: "warmup", request: "x" }], changes: [] });
  assert.deepEqual(result.proposed.sections, before.sections);
});

test("name matching ignores case and surrounding spaces", () => {
  const before = fullBefore();
  const proposed = board([warmup(), strength(), { ...wodOne(), name: "  wod 1 " }, cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [{ kind: "warmup", request: "x" }], changes: [] });
  assert.equal(result.proposed.sections.length, 5);
  assert.equal(result.proposed.sections.filter((s) => s.name === "WOD 2").length, 1);
});

test("a real removal without any side request stays removed", () => {
  const before = fullBefore();
  const proposed = board([warmup(), strength(), wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [], changes: ["Removed WOD 1"] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "WOD 2", "Cool-down"]);
  assert.deepEqual(result.requests, []);
});

test("removing every workout but one without side requests keeps just that one", () => {
  const before = fullBefore();
  const proposed = board([warmup(), wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.deepEqual(names(result), ["Warm-up", "WOD 2", "Cool-down"]);
});

test("dropping a warm-up is the chat's own job and stays dropped", () => {
  const before = fullBefore();
  const proposed = board([strength(), wodOne(), wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [], changes: ["Removed the warm-up"] });
  assert.deepEqual(names(result), ["Back Squat", "WOD 1", "WOD 2", "Cool-down"]);
  assert.deepEqual(result.requests, []);
});

// --- no-op proposals ------------------------------------------------------------------------------

test("a missing proposal is passed through untouched", () => {
  const requests = [{ kind: "warmup", request: "x" }];
  const result = guardedProposal({ before: fullBefore(), proposed: undefined, requests, changes: [] });
  assert.equal(result.proposed, undefined);
  assert.equal(result.requests, requests);
});

test("a proposal identical to the board returns undefined", () => {
  const before = fullBefore();
  const result = guardedProposal({ before, proposed: clone(before), requests: [], changes: [] });
  assert.equal(result.proposed, undefined);
});

test("key order inside sections does not make a proposal look changed", () => {
  const before = fullBefore();
  const proposed = clone(before);
  proposed.sections = proposed.sections.map((s) => Object.fromEntries(Object.entries(s).reverse()));
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.equal(result.proposed, undefined);
});

test("a side that lost only its order field is still no change", () => {
  const before = fullBefore();
  const proposed = clone(before);
  delete proposed.sections[0].sideBlockFirst;
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.equal(result.proposed, undefined);
});

test("a difference in reading alone is no change because the chat always blanks it", () => {
  const before = board(fullBefore().sections, { reading: "WOD 1 AMRAP 12" });
  const result = guardedProposal({ before, proposed: { ...clone(before), reading: "" }, requests: [], changes: [] });
  assert.equal(result.proposed, undefined);
});

test("an identical board with a builder request is still a proposal", () => {
  const before = fullBefore();
  const requests = [{ kind: "warmup", request: "x" }];
  const result = guardedProposal({ before, proposed: clone(before), requests, changes: [] });
  assert.notEqual(result.proposed, undefined);
  assert.deepEqual(result.requests, requests);
});

// --- placeholders ---------------------------------------------------------------------------------

test("a new title-only section is dropped from the proposal", () => {
  const before = fullBefore();
  const placeholder = section("accessory", "Accessory");
  const proposed = board([...clone(before.sections).slice(0, 4), placeholder, cooldown()], { title: "Monday B" });
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.ok(!names(result).includes("Accessory"));
  assert.equal(result.proposed.sections.length, 5);
});

test("a placeholder that only repeats its own name in text is dropped too", () => {
  const before = fullBefore();
  const placeholder = section("accessory", "Accessory", [], { text: " ACCESSORY " });
  const proposed = board([...clone(before.sections).slice(0, 4), placeholder, cooldown()], { title: "Monday B" });
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.ok(!names(result).includes("Accessory"));
});

test("a new section with real text but no movements is kept", () => {
  const before = fullBefore();
  const skill = section("skill", "Skill", [], { text: "Handstand walk practice 10 min" });
  const proposed = board([...clone(before.sections).slice(0, 4), skill, cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.ok(result.proposed, "guard dropped the notes-only block and returned no proposal");
  assert.ok(names(result).includes("Skill"));
});

test("a title-only warm-up that was scanned stays when the chat changes something else", () => {
  const scannedWarmup = section("warmup", "Warm-up");
  const before = board([scannedWarmup, strength(), wodOne()]);
  const proposed = board([clone(scannedWarmup), strength(), wodOne()], { title: "Monday B" });
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.deepEqual(result.proposed.sections[0], scannedWarmup);
  assert.equal(result.proposed.title, "Monday B");
});

test("a title-only cool-down the chat invents is removed and becomes a builder request", () => {
  const before = board([warmup(), strength(), wodOne()]);
  const proposed = board([warmup(), strength(), wodOne(), section("cooldown", "Cool-down")]);
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.ok(!result.proposed.sections.some((s) => s.kind === "cooldown"));
  assert.deepEqual(result.requests, [{ kind: "cooldown", request: "Cool-down" }]);
});

// --- chat-edited sides ----------------------------------------------------------------------------

test("a warm-up the chat edited is restored and the change line becomes a builder request", () => {
  const before = fullBefore();
  const proposed = clone(before);
  proposed.sections[0].text = "3 min row, 10 air squats";
  const result = guardedProposal({ before, proposed, requests: [], changes: ["Shorter warm-up", "More mobility"] });
  assert.deepEqual(result.proposed.sections, before.sections);
  assert.deepEqual(result.requests, [{ kind: "warmup", request: "Change the existing section: Shorter warm-up; More mobility" }]);
});

test("without change lines the edited text of the side is the request", () => {
  const before = fullBefore();
  const proposed = clone(before);
  proposed.sections[4].text = "10 min walk";
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.deepEqual(result.requests, [{ kind: "cooldown", request: "Change the existing section: 10 min walk" }]);
  assert.deepEqual(result.proposed.sections, before.sections);
});

test("without change lines and text the side's name is the request", () => {
  const before = fullBefore();
  const proposed = clone(before);
  proposed.sections[4].text = "";
  proposed.sections[4].name = "Easy finish";
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.deepEqual(result.requests, [{ kind: "cooldown", request: "Change the existing section: Easy finish" }]);
});

test("a warm-up the chat created from nothing is dropped and its text becomes the request", () => {
  const before = board([strength(), wodOne()]);
  const created = warmup({ text: "5 min jog then dynamic stretches" });
  const result = guardedProposal({ before, proposed: board([created, strength(), wodOne()]), requests: [], changes: [] });
  assert.ok(!result.proposed.sections.some((s) => s.kind === "warmup"));
  assert.deepEqual(result.requests, [{ kind: "warmup", request: "5 min jog then dynamic stretches" }]);
});

test("a side edited by the chat next to a workout edit is restored and asks nothing", () => {
  const before = fullBefore();
  const proposed = clone(before);
  proposed.sections[0].text = "drifted copy";
  proposed.sections[2].movements[0].targetValue = 20;
  const result = guardedProposal({ before, proposed, requests: [], changes: ["WOD 1 to 20 calories"] });
  assert.equal(result.proposed.sections[0].text, "5 min easy row");
  assert.equal(result.proposed.sections[2].movements[0].targetValue, 20);
  assert.deepEqual(result.requests, []);
});

test("an existing builder request for a kind is never doubled", () => {
  const before = fullBefore();
  const proposed = clone(before);
  proposed.sections[0].text = "drifted copy";
  const requests = [{ kind: "warmup", request: "shorter" }];
  const result = guardedProposal({ before, proposed, requests, changes: ["Shorter warm-up"] });
  assert.equal(result.requests.filter((r) => r.kind === "warmup").length, 1);
  assert.equal(result.requests[0].request, "shorter");
});

test("an untouched side comes back with its order flag even when the chat dropped it", () => {
  const before = fullBefore();
  const proposed = clone(before);
  delete proposed.sections[0].sideBlockFirst;
  proposed.title = "Monday B";
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.equal(result.proposed.sections[0].sideBlockFirst, true);
  assert.deepEqual(result.proposed.sections[0], before.sections[0]);
});

test("a side with sideBlockFirst false keeps false", () => {
  const before = board([warmup({ sideBlockFirst: false }), strength()]);
  const proposed = { ...clone(before), title: "Monday B" };
  delete proposed.sections[0].sideBlockFirst;
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.equal(result.proposed.sections[0].sideBlockFirst, false);
});

// --- board fields ---------------------------------------------------------------------------------

const fieldChanges = [
  ["title", "Tuesday"],
  ["activity", "functional"],
  ["boardKind", "wodDay"],
  ["classTimeCapMin", 60],
];

for (const [field, value] of fieldChanges) {
  test(`a change of ${field} alone passes with the sections intact`, () => {
    const before = fullBefore();
    const proposed = { ...clone(before), [field]: value };
    const result = guardedProposal({ before, proposed, requests: [], changes: [] });
    assert.notEqual(result.proposed, undefined);
    assert.equal(result.proposed[field], value);
    assert.deepEqual(result.proposed.sections, before.sections);
    assert.deepEqual(result.requests, []);
  });
}

test("a field change together with a lost workout in a builder turn restores the workout", () => {
  const before = fullBefore();
  const proposed = { ...board([warmup(), strength(), wodTwo(), cooldown()]), title: "Tuesday" };
  const result = guardedProposal({ before, proposed, requests: [{ kind: "warmup", request: "x" }], changes: [] });
  assert.equal(result.proposed.title, "Tuesday");
  assert.equal(result.proposed.sections.length, 5);
});

// --- isPlaceholder --------------------------------------------------------------------------------

test("isPlaceholder is true for a section without movements and text", () => {
  assert.equal(isPlaceholder(section("accessory", "Accessory")), true);
});

test("isPlaceholder is true when the text only repeats the name in another case", () => {
  assert.equal(isPlaceholder(section("accessory", "Accessory", [], { text: "accessory" })), true);
});

test("isPlaceholder is false when the section has movements", () => {
  assert.equal(isPlaceholder(section("accessory", "Accessory", [movement("curls", 12)])), false);
});

test("isPlaceholder is false when the text says more than the name", () => {
  assert.equal(isPlaceholder(section("warmup", "Warm-up", [], { text: "5 min jog" })), false);
});

test("isPlaceholder treats a missing movements list and a missing text as empty", () => {
  assert.equal(isPlaceholder({ kind: "skill", name: "Skill" }), true);
  assert.equal(isPlaceholder(undefined), true);
});

// --- known findings of the report -------------------------------------------------------------------

test("isPlaceholder keeps a block whose content sits only in notes", () => {
  const skill = section("skill", "Skill", [], { notes: "Handstand walk practice 10 min" });
  assert.equal(isPlaceholder(skill), false);
});

test("a new block with content only in notes survives the guard", () => {
  const before = fullBefore();
  const skill = section("skill", "Skill", [], { notes: "Handstand walk practice 10 min" });
  const proposed = board([...clone(before.sections).slice(0, 4), skill, cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [], changes: [] });
  assert.ok(result.proposed, "guard dropped the notes-only block and returned no proposal");
  assert.ok(names(result).includes("Skill"));
});

// Each family rewrites the number and the unit of a block the athlete never asked to touch. The guard receives only
// `changes` as free text (no list of touched blocks), so the title-only wording is the one signal it could use today.
const rewrites = [
  ["reps", movement("thrusters", 21), movement("thrusters", 21, "reps", { targetValue: 0, loads: [{ tier: "single", men: 21, women: 21, unit: "kg" }] })],
  ["calories", movement("cal row", 15, "calories"), movement("cal row", 0, "reps", { loads: [{ tier: "single", men: 15, women: 15, unit: "kg" }] })],
  ["meters", movement("running", 400, "meters"), movement("running", 400, "reps")],
  ["seconds", movement("plank", 60, "seconds"), movement("plank", 60, "reps", { loads: [{ tier: "single", men: 60, women: 60, unit: "kg" }] })],
  ["heights", movement("box jumps", 12, "reps"), movement("box jumps", 12, "reps", { loads: [{ tier: "single", men: 24, women: 20, unit: "kg" }] })],
];

const wodWith = (moved) => section("conditioning", "WOD 1", [moved], { format: "amrap", timeCapMin: 12 });

for (const [family, original, rewritten] of rewrites) {
  knownIssue(`a title-only request leaves an untouched ${family} block as it was`, "G-11: the guard does not restore blocks the chat had no reason to touch", () => {
    const block = wodWith(original);
    const before = board([strength(), block]);
    const proposed = board([strength(), wodWith(rewritten)], { title: "Tuesday" });
    const result = guardedProposal({ before, proposed, requests: [], changes: ["Title changed"] });
    assert.equal(result.proposed.title, "Tuesday");
    assert.deepEqual(result.proposed.sections[1], block);
  });
}

// --- the athlete's own edits must pass: a fix for G-11 may not undo them ---

test("a calorie target the athlete asked to raise keeps the edit", () => {
  const before = board([strength(), wodWith(movement("cal row", 15, "calories"))]);
  const proposed = board([strength(), wodWith(movement("cal row", 20, "calories"))]);
  const result = guardedProposal({ before, proposed, requests: [], changes: ["Cal Row raised to 20"] });
  const moved = result.proposed.sections[1].movements[0];
  assert.equal(moved.targetValue, 20);
  assert.equal(moved.targetUnit, "calories");
});

test("a load the athlete asked to change keeps the edit", () => {
  const thruster = (men, women) => movement("thrusters", 21, "reps", { loads: [{ tier: "rx", men, women, unit: "kg" }] });
  const before = board([strength(), wodWith(thruster(43, 30))]);
  const proposed = board([strength(), wodWith(thruster(52, 35))]);
  const result = guardedProposal({ before, proposed, requests: [], changes: ["Thruster load raised"] });
  assert.deepEqual(result.proposed.sections[1].movements[0].loads, [{ tier: "rx", men: 52, women: 35, unit: "kg" }]);
});

knownIssue("with two blocks edited, the named one keeps its edit and the other is restored", "G-11: no block is ever restored", () => {
  const before = board([strength(), wodOne(), wodTwo()]);
  const editedOne = section("conditioning", "WOD 1", [movement("cal row", 20, "calories")], { format: "amrap", timeCapMin: 12 });
  const rewrittenTwo = section("conditioning", "WOD 2", [movement("thrusters", 0, "reps", { loads: [{ tier: "single", men: 21, women: 21, unit: "kg" }] })], { format: "forTime", timeCapMin: 8 });
  const result = guardedProposal({ before, proposed: board([strength(), editedOne, rewrittenTwo]), requests: [], changes: ["Cal Row raised to 20"] });
  assert.equal(result.proposed.sections[1].movements[0].targetValue, 20);
  assert.deepEqual(result.proposed.sections[2], wodTwo());
});

// --- a board without sections ---

test("a before board without sections is treated as empty", () => {
  const result = guardedProposal({ before: { title: "x" }, proposed: board([strength()]), requests: [], changes: [] });
  assert.deepEqual(names(result), ["Back Squat"]);
});

test("a rewrite and a requested edit side by side keep the section order and the side flags", () => {
  const before = fullBefore();
  const edited = wodWith(movement("cal row", 20, "calories"));
  edited.name = "WOD 1";
  const proposed = board([warmup(), strength(), edited, wodTwo(), cooldown()]);
  const result = guardedProposal({ before, proposed, requests: [], changes: ["Cal Row raised to 20"] });
  assert.deepEqual(names(result), ["Warm-up", "Back Squat", "WOD 1", "WOD 2", "Cool-down"]);
  assert.equal(result.proposed.sections[0].sideBlockFirst, true);
});

test("isPlaceholder still treats a block with empty notes and no movements as a placeholder", () => {
  assert.equal(isPlaceholder(section("skill", "Skill", [], { notes: "   " })), true);
});
