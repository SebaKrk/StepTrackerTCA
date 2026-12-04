// Author: Sebastian Ściuba
"use strict";

/** A movement as the strict output schema delivers it: every key present. */
const movement = (overrides = {}) => ({
  rawName: "",
  name: "",
  segment: "round",
  targetValue: 0,
  targetUnit: "reps",
  targetValueWomen: 0,
  repRangeMax: 0,
  perSide: false,
  maxEffort: false,
  sets: [],
  loads: [],
  restAfterSetSec: 0,
  alternatives: [],
  complexParts: [],
  ...overrides,
});

/** A section as the strict output schema delivers it: every key present. */
const section = (overrides = {}) => ({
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
  movements: [],
  roundCount: 0,
  restBetweenRoundsSec: 0,
  writtenDurationMin: 0,
  kind: "conditioning",
  name: "",
  notes: "",
  uncertain: [],
  ...overrides,
});

/** A board around the given sections. */
const board = (sections) => ({
  reading: "",
  title: "",
  classTimeCapMin: 0,
  sections,
  boardKind: "wodDay",
  activity: "crossTraining",
});

/** One rx load tier with a men / women pair. */
const rxLoad = (men, women, unit = "kg") => ({ tier: "rx", men, women, unit });

/** A board holding one movement in one conditioning section, and the movement as it comes out. */
const throughOneMovement = (guard, moved, sectionOverrides = {}) => {
  const out = guard(board([section({ ...sectionOverrides, movements: [moved] })]));
  return out.sections[0].movements[0];
};

module.exports = { movement, section, board, rxLoad, throughOneMovement };
