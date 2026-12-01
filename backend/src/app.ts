import express from "express";
import helmet from "helmet";
import cors from "cors";
import { env } from "./config/env.js";
import { productsRouter } from "./modules/product/product.routes.js";
import { notFound } from "./middleware/not-found.js";
import { errorHandler } from "./middleware/error-handler.js";

// dev
import { fileURLToPath } from "node:url";

export const app = express();

app.use(helmet());
if (!env.isProduction) app.use(cors());
app.use(express.json({ limit: "1mb" }));

app.use("/api/products", productsRouter);

// path-to-regexp v8: `*` and `:param?` are invalid, use `/*splat`
app.use("/api/*splat", notFound);
app.use(errorHandler);

// dev only: Caddy serves /uploads in production
if (!env.isProduction) {
  app.use("/uploads", express.static(fileURLToPath(new URL("../uploads", import.meta.url))));
}
