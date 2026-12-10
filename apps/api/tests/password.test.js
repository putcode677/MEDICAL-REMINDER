import assert from "node:assert/strict";
import test from "node:test";
import { hashPassword, verifyPassword } from "../src/services/password.js";

test("hashPassword stores a salted scrypt hash and verifies the password", async () => {
  const password = "unit-test-password-only";
  const encodedHash = await hashPassword(password);

  assert.match(encodedHash, /^scrypt\$32768\$8\$1\$[A-Za-z0-9_-]{22}\$[A-Za-z0-9_-]{86}$/);
  assert.equal(encodedHash.includes(password), false);
  assert.equal(await verifyPassword(password, encodedHash), true);
  assert.equal(await verifyPassword("different-unit-test-password", encodedHash), false);
});

test("hashPassword uses a distinct random salt for each hash", async () => {
  const password = "another-unit-test-password";

  assert.notEqual(await hashPassword(password), await hashPassword(password));
});

test("verifyPassword rejects malformed encoded hashes", async () => {
  assert.equal(await verifyPassword("unit-test-password-only", "not-a-password-hash"), false);
});

test("hashPassword rejects empty and oversized password input", async () => {
  await assert.rejects(hashPassword(""), TypeError);
  await assert.rejects(hashPassword("x".repeat(1025)), RangeError);
});
