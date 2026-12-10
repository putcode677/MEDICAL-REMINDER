import assert from "node:assert/strict";
import test from "node:test";
import request from "supertest";
import { createApp } from "../src/app.js";
import { hashPassword } from "../src/services/password.js";

const TEST_PASSWORD = "auth-route-unit-test-password";
const NOW = new Date("2026-01-01T00:00:00.000Z");
const SESSION_LIFETIME_MS = 60 * 60 * 1000;

async function createTestApp({ emailVerifiedAt = null } = {}) {
  const account = {
    id: "00000000-0000-4000-8000-000000000001",
    email: "person@example.test",
    passwordHash: await hashPassword(TEST_PASSWORD),
    status: "ACTIVE",
    emailVerifiedAt,
  };
  const sessions = new Map();
  const repository = {
    async findAccountByEmail(email) {
      return email === account.email ? account : null;
    },
    async createSession(session) {
      sessions.set(session.tokenHash, { ...session, account, revokedAt: null });
    },
    async findActiveSessionByTokenHash(tokenHash, now) {
      const session = sessions.get(tokenHash);
      if (
        !session ||
        session.revokedAt !== null ||
        session.expiresAt <= now ||
        session.account.status !== "ACTIVE"
      ) {
        return null;
      }

      session.lastUsedAt = now;
      return session;
    },
    async revokeSessionByTokenHash(tokenHash, revokedAt) {
      const session = sessions.get(tokenHash);
      if (session && session.revokedAt === null) {
        session.revokedAt = revokedAt;
      }
    },
    sessions,
  };

  return {
    account,
    app: createApp({
      authRepository: repository,
      sessionLifetimeMs: SESSION_LIFETIME_MS,
      secureCookies: true,
      now: () => new Date(NOW),
    }),
    repository,
  };
}

function getSessionCookie(response) {
  const cookie = response.headers["set-cookie"]?.find((value) =>
    value.startsWith("__Host-mhealth_session="),
  );
  assert.ok(cookie, "expected session cookie");
  return cookie.split(";", 1)[0];
}

test("login issues an opaque hashed session and marks unverified access as limited", async () => {
  const { app, repository } = await createTestApp();
  const response = await request(app)
    .post("/api/auth/login")
    .send({ email: " PERSON@example.test ", password: TEST_PASSWORD });

  assert.equal(response.status, 200);
  assert.deepEqual(response.body, {
    account: {
      id: "00000000-0000-4000-8000-000000000001",
      email: "person@example.test",
      emailVerified: false,
    },
    access: "LIMITED",
  });

  const cookie = getSessionCookie(response);
  const rawToken = cookie.slice(cookie.indexOf("=") + 1);
  assert.match(rawToken, /^[A-Za-z0-9_-]{43}$/);
  assert.match(response.headers["set-cookie"][0], /HttpOnly/);
  assert.match(response.headers["set-cookie"][0], /Secure/);
  assert.match(response.headers["set-cookie"][0], /SameSite=Strict/);
  assert.equal(JSON.stringify(response.body).includes(rawToken), false);
  assert.equal(repository.sessions.size, 1);

  const [tokenHash, session] = [...repository.sessions.entries()][0];
  assert.match(tokenHash, /^[a-f0-9]{64}$/);
  assert.notEqual(tokenHash, rawToken);
  assert.equal(session.accountId, "00000000-0000-4000-8000-000000000001");
  assert.equal(session.expiresAt.getTime(), NOW.getTime() + SESSION_LIFETIME_MS);
});

test("session lookup reports limited access and logout revokes the session", async () => {
  const { app } = await createTestApp();
  const login = await request(app)
    .post("/api/auth/login")
    .send({ email: "person@example.test", password: TEST_PASSWORD });
  const cookie = getSessionCookie(login);

  const currentAccount = await request(app).get("/api/auth/me").set("Cookie", cookie);
  assert.equal(currentAccount.status, 200);
  assert.equal(currentAccount.body.access, "LIMITED");
  assert.equal(currentAccount.body.account.emailVerified, false);

  const logout = await request(app)
    .post("/api/auth/logout")
    .set("Cookie", cookie);
  assert.equal(logout.status, 204);
  assert.match(logout.headers["set-cookie"][0], /Max-Age=0/);

  const afterLogout = await request(app)
    .get("/api/auth/me")
    .set("Cookie", cookie);
  assert.equal(afterLogout.status, 401);
});

test("verified accounts are authenticated without implying patient verification", async () => {
  const { app } = await createTestApp({
    emailVerifiedAt: new Date("2026-01-01T00:00:00.000Z"),
  });
  const response = await request(app)
    .post("/api/auth/login")
    .send({ email: "person@example.test", password: TEST_PASSWORD });

  assert.equal(response.status, 200);
  assert.equal(response.body.account.emailVerified, true);
  assert.equal(response.body.access, "EMAIL_VERIFIED");
  assert.equal("patientVerified" in response.body.account, false);
});

test("registration stays unavailable until email verification delivery is configured", async () => {
  const { app, repository } = await createTestApp();
  const response = await request(app)
    .post("/api/auth/register")
    .send({ email: "person@example.test", password: TEST_PASSWORD });

  assert.equal(response.status, 503);
  assert.deepEqual(response.body, { error: "REGISTRATION_UNAVAILABLE" });
  assert.equal(repository.sessions.size, 0);
});

test("invalid credentials use the same response for unknown and incorrect accounts", async () => {
  const { app } = await createTestApp();

  const incorrectPassword = await request(app)
    .post("/api/auth/login")
    .send({ email: "person@example.test", password: "wrong-unit-test-password" });
  const unknownAccount = await request(app)
    .post("/api/auth/login")
    .send({ email: "unknown@example.test", password: "wrong-unit-test-password" });

  assert.equal(incorrectPassword.status, 401);
  assert.deepEqual(incorrectPassword.body, { error: "INVALID_CREDENTIALS" });
  assert.equal(unknownAccount.status, 401);
  assert.deepEqual(unknownAccount.body, { error: "INVALID_CREDENTIALS" });
});

test("auth endpoints fail explicitly when persistence is not configured", async () => {
  const app = createApp({ secureCookies: false });
  const response = await request(app)
    .post("/api/auth/login")
    .send({ email: "person@example.test", password: TEST_PASSWORD });

  assert.equal(response.status, 503);
  assert.deepEqual(response.body, {
    error: "AUTHENTICATION_STORAGE_UNAVAILABLE",
  });
});
