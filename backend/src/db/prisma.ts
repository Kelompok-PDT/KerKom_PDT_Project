import { PrismaClient } from "../../prisma/generated/prisma/client.js";
import { PrismaMariaDb } from "@prisma/adapter-mariadb";
import { env } from "../config/env.js";

const url = process.env.DATABASE_URL;
if (!url) throw new Error("DATABASE_URL is not set");

// Prisma CLI reads mysql://, the mariadb driver rejects it and wants mariadb://
const adapter = new PrismaMariaDb(env.databaseUrl.replace(/^mysql:\/\//, "mariadb://"));

export const prisma = new PrismaClient({ adapter });
