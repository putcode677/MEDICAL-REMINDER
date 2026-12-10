import { createApp } from "./app.js";
import { createAuthRepository } from "./services/authRepository.js";
import { createPrismaClient } from "./services/prismaClient.js";

const port = Number(process.env.PORT ?? 3000);

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new RangeError("PORT must be an integer between 1 and 65535");
}

const prisma = process.env.DATABASE_URL ? createPrismaClient() : null;
const app = createApp({
  authRepository: prisma ? createAuthRepository(prisma) : null,
});

app.listen(port, () => {
  console.log(`M-Health API listening on port ${port}`);
});
