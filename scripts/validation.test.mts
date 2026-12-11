// Run with: npm test (needs Node 22.18+, which runs TypeScript directly)
import { test } from "node:test";
import assert from "node:assert/strict";
import { normalizeMobile, validateFullName, validateIndianMobile } from "../src/lib/validation.ts";

test("normalizeMobile strips country code, leading zero and formatting", () => {
  assert.equal(normalizeMobile("+91 98400 12345"), "9840012345");
  assert.equal(normalizeMobile("919840012345"), "9840012345");
  assert.equal(normalizeMobile("09840012345"), "9840012345");
  assert.equal(normalizeMobile("98400-12345"), "9840012345");
});

test("validateIndianMobile matches the API rule", () => {
  assert.equal(validateIndianMobile("9840012345"), null);
  assert.notEqual(validateIndianMobile("5840012345"), null);
  assert.notEqual(validateIndianMobile("984001234"), null);
  assert.notEqual(validateIndianMobile(""), null);
});

test("validateFullName accepts Tamil and English names, rejects digits", () => {
  assert.equal(validateFullName("Eniya R"), null);
  assert.equal(validateFullName("ஆதித்யா"), null);
  assert.notEqual(validateFullName("A"), null);
  assert.notEqual(validateFullName("R2D2"), null);
});
