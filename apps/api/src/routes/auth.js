import { createHash, randomBytes } from "node:crypto";
import { Router } from "express";
import { hashPassword, verifyPassword } from "../services/password.js";

const DEFAULT_SESSION_LIFETIME_MS = 8 * 60 * 60 * 1000;
const SESSION_TOKEN_PATTERN = /^[A-Za-z0-9_-]{43}$/;
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const COOKIE_PATH = "/";

let dummyPasswordHashPromise;

function getDummyPasswordHash() {
  dummyPasswordHashPromise ??= hashPassword(randomBytes(32).toString("base64url"));
  return dummyPasswordHashPromise;
}

function hashSessionToken(token) {
  return createHash("sha256").update(token, "utf8").digest("hex");
}

function readSessionToken(request, cookieName) {
  const cookies = request.get("cookie");
  if (!cookies) {
    return null;
  }

  for (const cookie of cookies.split(";")) {
    const separator = cookie.indexOf("=");
    if (separator < 0 || cookie.slice(0, separator).trim() !== cookieName) {
      continue;
    }

    const value = cookie.slice(separator + 1).trim();
    return SESSION_TOKEN_PATTERN.test(value) ? value : null;
  }

  return null;
}

function serializeCookie(name, value, { maxAgeSeconds, secure }) {
  const attributes = [
    `${name}=${value}`,
    `Path=${COOKIE_PATH}`,
    "HttpOnly",
    "SameSite=Strict",
    `Max-Age=${maxAgeSeconds}`,
  ];

  if (secure) {
    attributes.push("Secure");
  }

  return attributes.join("; ");
}

function clearSessionCookie(response, cookieName, secure) {
  response.append(
    "Set-Cookie",
    serializeCookie(cookieName, "", { maxAgeSeconds: 0, secure }),
  );
}

function serviceUnavailable(response) {
  response
    .status(503)
    .json({ error: "AUTHENTICATION_STORAGE_UNAVAILABLE" });
}

function serviceError(response, operation, error) {
  console.error(`Authentication ${operation} failed`, {
    errorName: error instanceof Error ? error.name : "UnknownError",
  });
  response.status(500).json({ error: "AUTHENTICATION_SERVICE_ERROR" });
}

function accountResponse(account) {
  return {
    account: {
      id: account.id,
      email: account.email,
      emailVerified: account.emailVerifiedAt !== null,
    },
    access: account.emailVerifiedAt === null ? "LIMITED" : "EMAIL_VERIFIED",
  };
}

export default function authRouter({
  repository,
  sessionLifetimeMs = DEFAULT_SESSION_LIFETIME_MS,
  secureCookies = process.env.NODE_ENV === "production",
  now = () => new Date(),
} = {}) {
  const router = Router();
  const cookieName = secureCookies
    ? "__Host-mhealth_session"
    : "mhealth_session";

  router.use((_request, response, next) => {
    response.set("Cache-Control", "no-store");
    next();
  });

  router.post("/register", (_request, response) => {
    response.status(503).json({ error: "REGISTRATION_UNAVAILABLE" });
  });

  router.post("/login", async (request, response) => {
    if (!repository) {
      return serviceUnavailable(response);
    }

    const { email, password } = request.body ?? {};
    if (
      typeof email !== "string" ||
      typeof password !== "string" ||
      email.trim().length === 0 ||
      email.trim().length > 254 ||
      !EMAIL_PATTERN.test(email.trim()) ||
      Buffer.byteLength(password, "utf8") === 0 ||
      Buffer.byteLength(password, "utf8") > 1024
    ) {
      return response.status(400).json({ error: "INVALID_REQUEST" });
    }

    const normalizedEmail = email.trim().toLowerCase();

    try {
      const account = await repository.findAccountByEmail(normalizedEmail);
      const passwordHash =
        account?.passwordHash ?? (await getDummyPasswordHash());
      const passwordMatches = await verifyPassword(password, passwordHash);

      if (!account || !passwordMatches || account.status !== "ACTIVE") {
        return response.status(401).json({ error: "INVALID_CREDENTIALS" });
      }

      if (!Number.isSafeInteger(sessionLifetimeMs) || sessionLifetimeMs <= 0) {
        throw new RangeError("Session lifetime must be a positive safe integer");
      }

      const sessionToken = randomBytes(32).toString("base64url");
      const createdAt = now();
      const expiresAt = new Date(createdAt.getTime() + sessionLifetimeMs);

      await repository.createSession({
        accountId: account.id,
        tokenHash: hashSessionToken(sessionToken),
        createdAt,
        expiresAt,
      });

      response.append(
        "Set-Cookie",
        serializeCookie(cookieName, sessionToken, {
          maxAgeSeconds: Math.floor(sessionLifetimeMs / 1000),
          secure: secureCookies,
        }),
      );

      return response.status(200).json(accountResponse(account));
    } catch (error) {
      return serviceError(response, "login", error);
    }
  });

  router.get("/me", async (request, response) => {
    if (!repository) {
      return serviceUnavailable(response);
    }

    const sessionToken = readSessionToken(request, cookieName);
    if (!sessionToken) {
      clearSessionCookie(response, cookieName, secureCookies);
      return response.status(401).json({ error: "AUTHENTICATION_REQUIRED" });
    }

    try {
      const session = await repository.findActiveSessionByTokenHash(
        hashSessionToken(sessionToken),
        now(),
      );

      if (!session || session.account.status !== "ACTIVE") {
        clearSessionCookie(response, cookieName, secureCookies);
        return response.status(401).json({ error: "AUTHENTICATION_REQUIRED" });
      }

      return response.status(200).json(accountResponse(session.account));
    } catch (error) {
      return serviceError(response, "session lookup", error);
    }
  });

  router.post("/logout", async (request, response) => {
    if (!repository) {
      return serviceUnavailable(response);
    }

    const sessionToken = readSessionToken(request, cookieName);
    if (!sessionToken) {
      clearSessionCookie(response, cookieName, secureCookies);
      return response.status(204).end();
    }

    try {
      await repository.revokeSessionByTokenHash(
        hashSessionToken(sessionToken),
        now(),
      );
      clearSessionCookie(response, cookieName, secureCookies);
      return response.status(204).end();
    } catch (error) {
      return serviceError(response, "logout", error);
    }
  });

  return router;
}
