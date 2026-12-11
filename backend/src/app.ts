import express from "express";
import helmet from "helmet";
import cors from "cors";
import { fileURLToPath } from "node:url";
import { env } from "./config/env.js";
import { authRouter } from "./modules/auth/auth.routes.js";
import { adminProductsRouter } from "./modules/product/admin-product.routes.js";
import { productsRouter } from "./modules/product/product.routes.js";
import { uploadsRouter } from "./modules/upload/upload.routes.js";
import { notFound } from "./middleware/not-found.js";
import { errorHandler } from "./middleware/error-handler.js";

export const app = express();

app.use(helmet());
if (!env.isProduction) app.use(cors());
app.use(express.json({ limit: "1mb" }));

app.use("/api/auth", authRouter);
app.use("/api/admin/products", adminProductsRouter);
app.use("/api/admin/uploads", uploadsRouter);
app.use("/api/products", productsRouter);

// path-to-regexp v8: `*` and `:param?` are invalid, use `/*splat`
app.use("/api/*splat", notFound);
app.use(errorHandler);

// dev only: Caddy serves /uploads in production
if (!env.isProduction) {
  app.use("/uploads", express.static(fileURLToPath(new URL("../uploads", import.meta.url))));
}
