import type { NextFunction, Request, Response } from "express";
import jwt from "jsonwebtoken";

import { env } from "../../config/env.js";

/**
 * Every `/api/admin/*` route passes through here. The token is application
 * auth, not host auth, so the same rule works behind Caddy or a bare port.
 */
export function requireAdmin(req: Request, res: Response, next: NextFunction) {
  const header = req.headers.authorization;
  const token = header?.startsWith("Bearer ") ? header.slice(7).trim() : "";

  if (!token) {
    return void res
      .status(401)
      .json({ error: "Sesi berakhir. Silakan masuk lagi." });
  }

  try {
    jwt.verify(token, env.jwtSecret);
    next();
  } catch {
    res.status(401).json({ error: "Sesi berakhir. Silakan masuk lagi." });
  }
}
