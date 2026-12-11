import { Router } from "express";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { z } from "zod";

import { env } from "../../config/env.js";
import { prisma } from "../../db/prisma.js";
import { badRequest } from "../../middleware/bad-request.js";

// bcrypt reads at most 72 bytes; reject the rest instead of silently cutting it.
const loginSchema = z.object({
  email: z.string().trim().min(1, "Email wajib diisi.").max(200, "Email terlalu panjang."),
  password: z
    .string()
    .min(1, "Password wajib diisi.")
    .refine(
      (value) => Buffer.byteLength(value, "utf8") <= 72,
      "Password maksimal 72 byte.",
    ),
});

export const authRouter = Router();

authRouter.post("/login", async (req, res) => {
  const parsed = loginSchema.safeParse(req.body);
  if (!parsed.success) return badRequest(res, parsed.error);

  const admin = await prisma.admin.findUnique({
    where: { email: parsed.data.email },
  });
  const valid = admin
    ? await bcrypt.compare(parsed.data.password, admin.passwordHash)
    : false;

  if (!admin || !valid) {
    return res.status(401).json({ error: "Email atau password salah." });
  }

  const token = jwt.sign({ sub: String(admin.id) }, env.jwtSecret, {
    expiresIn: "7d",
  });
  res.json({ token, admin: { id: admin.id, email: admin.email } });
});
