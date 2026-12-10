import { randomBytes, scrypt as scryptCallback, timingSafeEqual } from "node:crypto";
import { promisify } from "node:util";

const scrypt = promisify(scryptCallback);
const SALT_LENGTH = 16;
const KEY_LENGTH = 64;
const MAX_PASSWORD_BYTES = 1024;
const SCRYPT_OPTIONS = {
  N: 32_768,
  r: 8,
  p: 1,
  maxmem: 64 * 1024 * 1024,
};
const HASH_PREFIX = `scrypt$${SCRYPT_OPTIONS.N}$${SCRYPT_OPTIONS.r}$${SCRYPT_OPTIONS.p}`;

function assertPassword(password) {
  if (typeof password !== "string" || Buffer.byteLength(password, "utf8") === 0) {
    throw new TypeError("Password must be a non-empty string");
  }

  if (Buffer.byteLength(password, "utf8") > MAX_PASSWORD_BYTES) {
    throw new RangeError(`Password must not exceed ${MAX_PASSWORD_BYTES} UTF-8 bytes`);
  }
}

export async function hashPassword(password) {
  assertPassword(password);

  const salt = randomBytes(SALT_LENGTH);
  const derivedKey = await scrypt(password, salt, KEY_LENGTH, SCRYPT_OPTIONS);

  return `${HASH_PREFIX}$${salt.toString("base64url")}$${derivedKey.toString("base64url")}`;
}

export async function verifyPassword(password, encodedHash) {
  assertPassword(password);

  if (typeof encodedHash !== "string") {
    return false;
  }

  const parts = encodedHash.split("$");
  if (parts.length !== 6 || parts.slice(0, 4).join("$") !== HASH_PREFIX) {
    return false;
  }

  const [, , , , encodedSalt, encodedKey] = parts;
  if (!/^[A-Za-z0-9_-]{22}$/.test(encodedSalt) || !/^[A-Za-z0-9_-]{86}$/.test(encodedKey)) {
    return false;
  }

  const salt = Buffer.from(encodedSalt, "base64url");
  const expectedKey = Buffer.from(encodedKey, "base64url");
  if (
    salt.length !== SALT_LENGTH ||
    expectedKey.length !== KEY_LENGTH ||
    salt.toString("base64url") !== encodedSalt ||
    expectedKey.toString("base64url") !== encodedKey
  ) {
    return false;
  }

  const actualKey = await scrypt(password, salt, KEY_LENGTH, SCRYPT_OPTIONS);
  return timingSafeEqual(actualKey, expectedKey);
}
