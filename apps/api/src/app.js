import express from "express";
import helmet from "helmet";
import healthRouter from "./routes/health.js";

const app = express();

app.disable("x-powered-by");
app.use(helmet());
app.use("/api/health", healthRouter);

export default app;
