import express from "express";
import helmet from "helmet";
import authRouter from "./routes/auth.js";
import healthRouter from "./routes/health.js";

export function createApp(options = {}) {
  const app = express();

  app.disable("x-powered-by");
  app.use(helmet());
  app.use(express.json({ limit: "10kb" }));
  app.use("/api/health", healthRouter);
  app.use(
    "/api/auth",
    authRouter({
      repository: options.authRepository,
      sessionLifetimeMs: options.sessionLifetimeMs,
      secureCookies: options.secureCookies,
      now: options.now,
    }),
  );

  return app;
}

const app = createApp();

export default app;
