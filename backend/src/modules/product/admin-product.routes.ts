import { rm } from "node:fs/promises";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

import type { Response } from "express";
import { Router } from "express";
import { z } from "zod";

import { prisma } from "../../db/prisma.js";
import { badRequest } from "../../middleware/bad-request.js";
import { requireAdmin } from "../auth/require-admin.js";
import { prismaCode, productData, productInputSchema } from "./product.schema.js";

const productsRoot = fileURLToPath(new URL("../../../uploads/products", import.meta.url));

const reorderSchema = z
  .array(
    z.object({
      id: z.number().int().positive(),
      sortOrder: z.number().int().min(0).max(1_000_000),
    }),
  )
  .min(1, "Tidak ada produk untuk diurutkan.")
  .max(500, "Terlalu banyak produk sekaligus.");

const activationSchema = z.object({
  isActive: z.boolean({ error: "Status harus true atau false." }),
});

export const adminProductsRouter = Router();

adminProductsRouter.use(requireAdmin);

adminProductsRouter.get("/", async (_req, res) => {
  const products = await prisma.product.findMany({
    orderBy: [{ sortOrder: "asc" }, { id: "asc" }],
  });
  res.json(products);
});

adminProductsRouter.get("/:id", async (req, res) => {
  const id = productId(req.params.id);
  if (id === null) return notFound(res);

  const product = await prisma.product.findUnique({ where: { id } });
  if (!product) return notFound(res);
  res.json(product);
});

adminProductsRouter.post("/", async (req, res) => {
  const parsed = productInputSchema.safeParse(req.body);
  if (!parsed.success) return badRequest(res, parsed.error);

  try {
    const product = await prisma.product.create({ data: productData(parsed.data) });
    res.status(201).json(product);
  } catch (error) {
    if (prismaCode(error) === "P2002") return duplicateSlug(res);
    throw error;
  }
});

// Must stay above `/:id`, or Express treats "reorder" as an id.
adminProductsRouter.patch("/reorder", async (req, res) => {
  const parsed = reorderSchema.safeParse(req.body);
  if (!parsed.success) return badRequest(res, parsed.error);

  if (new Set(parsed.data.map((row) => row.id)).size !== parsed.data.length) {
    return res.status(400).json({ error: "Setiap produk boleh muncul sekali." });
  }

  try {
    await prisma.$transaction(
      parsed.data.map((row) =>
        prisma.product.update({
          where: { id: row.id },
          data: { sortOrder: row.sortOrder },
        }),
      ),
    );
  } catch (error) {
    if (prismaCode(error) === "P2025") return notFound(res);
    throw error;
  }

  res.json({ ok: true });
});

adminProductsRouter.put("/:id", async (req, res) => {
  const id = productId(req.params.id);
  if (id === null) return notFound(res);

  const parsed = productInputSchema.safeParse(req.body);
  if (!parsed.success) return badRequest(res, parsed.error);

  try {
    const product = await prisma.product.update({
      where: { id },
      data: productData(parsed.data),
    });
    res.json(product);
  } catch (error) {
    if (prismaCode(error) === "P2002") return duplicateSlug(res);
    if (prismaCode(error) === "P2025") return notFound(res);
    throw error;
  }
});

adminProductsRouter.patch("/:id", async (req, res) => {
  const id = productId(req.params.id);
  if (id === null) return notFound(res);

  const parsed = activationSchema.safeParse(req.body);
  if (!parsed.success) return badRequest(res, parsed.error);

  try {
    const product = await prisma.product.update({
      where: { id },
      data: { isActive: parsed.data.isActive },
    });
    res.json(product);
  } catch (error) {
    if (prismaCode(error) === "P2025") return notFound(res);
    throw error;
  }
});

adminProductsRouter.delete("/:id", async (req, res) => {
  const id = productId(req.params.id);
  if (id === null) return notFound(res);

  try {
    const product = await prisma.product.delete({ where: { id } });
    await removeImages(product.images);
    res.status(204).end();
  } catch (error) {
    if (prismaCode(error) === "P2025") return notFound(res);
    throw error;
  }
});

function productId(value: string): number | null {
  const id = Number(value);
  return Number.isInteger(id) && id > 0 ? id : null;
}

function notFound(res: Response) {
  return res.status(404).json({ error: "Produk tidak ditemukan." });
}

function duplicateSlug(res: Response) {
  return res.status(409).json({ error: "Slug sudah dipakai produk lain." });
}

/** Best effort: a missing file must not turn a successful delete into a 500. */
async function removeImages(images: unknown) {
  if (!Array.isArray(images)) return;

  for (const image of images) {
    if (typeof image !== "string" || !image.startsWith("/uploads/products/")) continue;
    const name = image.slice("/uploads/products/".length);
    if (!/^[A-Za-z0-9][A-Za-z0-9._-]*$/.test(name)) continue;
    await rm(join(productsRoot, name), { force: true });
  }
}
