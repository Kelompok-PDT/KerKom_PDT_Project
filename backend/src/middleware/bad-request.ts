import type { Response } from "express";
import type { ZodError } from "zod";

/** One shape for every failed body: a headline plus field-level details. */
export function badRequest(res: Response, error: ZodError) {
  return res.status(400).json({
    error: "Data tidak valid.",
    details: error.issues.map((issue) => ({
      path: issue.path.join("."),
      message: issue.message,
    })),
  });
}
