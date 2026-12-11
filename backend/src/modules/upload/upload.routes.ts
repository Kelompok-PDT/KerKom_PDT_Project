import { randomUUID } from "node:crypto";
import { mkdirSync } from "node:fs";
import { extname } from "node:path";
import { fileURLToPath } from "node:url";

import { Router } from "express";
import multer from "multer";

import { requireAdmin } from "../auth/require-admin.js";

const productsRoot = fileURLToPath(new URL("../../../uploads/products", import.meta.url));
mkdirSync(productsRoot, { recursive: true });

const extensions: Record<string, string> = {
  "image/jpeg": ".jpg",
  "image/png": ".png",
  "image/webp": ".webp",
};

const upload = multer({
  storage: multer.diskStorage({
    destination: productsRoot,
    filename: (_req, file, cb) => {
      const ext = extensions[file.mimetype] ?? extname(file.originalname);
      cb(null, `${Date.now()}-${randomUUID().slice(0, 8)}${ext}`);
    },
  }),
  limits: { fileSize: 2 * 1024 * 1024, files: 1 },
  fileFilter: (_req, file, cb) => {
    if (file.mimetype in extensions) return cb(null, true);
    cb(Object.assign(new Error("unsupported image type"), { code: "UNSUPPORTED_IMAGE" }));
  },
});

export const uploadsRouter = Router();

uploadsRouter.use(requireAdmin);

uploadsRouter.post("/", (req, res, next) => {
  upload.single("file")(req, res, (error: unknown) => {
    if (error) {
      if (error instanceof multer.MulterError) {
        if (error.code === "LIMIT_FILE_SIZE") {
          return res.status(413).json({ error: "Ukuran gambar maksimal 2 MB." });
        }
        return res.status(400).json({ error: "Gambar tidak bisa diproses." });
      }
      if ((error as { code?: string }).code === "UNSUPPORTED_IMAGE") {
        return res.status(415).json({ error: "Gambar harus JPG, PNG, atau WebP." });
      }
      return next(error);
    }

    if (!req.file) {
      return res.status(400).json({ error: "Pilih gambar yang mau diunggah." });
    }

    res.status(201).json({ path: `/uploads/products/${req.file.filename}` });
  });
});
