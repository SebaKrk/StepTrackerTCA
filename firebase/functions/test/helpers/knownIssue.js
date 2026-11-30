// Author: Sebastian Ściuba
"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");

/**
 * A test for a defect that is not fixed yet. It passes while the assertion fails and goes red when the
 * assertion starts passing, so a fixed finding cannot keep its marker. Any error other than a failed
 * assertion (a TypeError in the test or the code) is rethrown: that is a broken test, not the known issue.
 */
const knownIssue = (name, reason, fn) =>
  test(`[known issue] ${name}`, async () => {
    try {
      await fn();
    } catch (error) {
      if (error?.code === "ERR_ASSERTION") return;
      throw error;
    }
    assert.fail(`${reason} -- this now passes: remove the known-issue marker`);
  });

/** A plain test when `reason` is empty, a known issue otherwise. */
const check = (name, reason, fn) => (reason ? knownIssue(name, reason, fn) : test(name, fn));

module.exports = { knownIssue, check };
