import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../generated/prisma/client.ts";

export function createPrismaClient(connectionString = process.env.DATABASE_URL) {
  if (typeof connectionString !== "string" || connectionString.length === 0) {
    throw new Error("DATABASE_URL must be configured before using authentication");
  }

  const adapter = new PrismaPg({ connectionString });
  return new PrismaClient({ adapter });
}
