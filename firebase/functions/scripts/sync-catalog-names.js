// Author: Sebastian Ściuba
"use strict";

// Keeps the movement names in the scan prompt equal to the app's exercise catalog.
// Run after the catalog changes:  node scripts/sync-catalog-names.js

const fs = require("node:fs");
const path = require("node:path");

const CATALOG_FILE = path.join(__dirname, "..", "..", "..", "SharedModels", "Sources", "SharedModels", "SharedEnum", "ExerciseType", "ExerciseType.swift");
const PROMPT_FILE = path.join(__dirname, "..", "src", "boardPrompt.txt");
const HEADING = /(CATALOG NAMES \([^\n]*\):\n)([^\n]*)/;

/** Lower-case display names of every catalog movement, sorted, without the unknown entry. */
function catalogNames(swiftSource) {
  const names = new Set();
  for (const match of swiftSource.matchAll(/case \.\w+:\s*return "([^"]+)"/g)) {
    const name = match[1].toLowerCase();
    if (name !== "unknown exercise") names.add(name);
  }
  return [...names].sort();
}

/** The prompt text with the catalog line replaced by `names`. */
function withNames(prompt, names) {
  if (!HEADING.test(prompt)) throw new Error("CATALOG NAMES heading not found in boardPrompt.txt");
  return prompt.replace(HEADING, (_, heading) => `${heading}${names.join(", ")}`);
}

module.exports = { catalogNames, withNames, CATALOG_FILE, PROMPT_FILE };

if (require.main === module) {
  const names = catalogNames(fs.readFileSync(CATALOG_FILE, "utf8"));
  fs.writeFileSync(PROMPT_FILE, withNames(fs.readFileSync(PROMPT_FILE, "utf8"), names));
  console.log(`${names.length} catalog names written to boardPrompt.txt`);
}
