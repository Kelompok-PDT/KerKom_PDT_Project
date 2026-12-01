import express from "express";
import helmet from "helmet";
import cors from "cors";
import { env } from "./config/env.js";
import { productsRouter } from "./modules/product/product.routes.js";
import { notFound } from "./middleware/not-found.js";
import { errorHandler } from "./middleware/error-handler.js";

export const app = express();

app.use(helmet());
if (!env.isProduction) app.use(cors());
app.use(express.json({ limit: "1mb" }));

app.use("/api/products", productsRouter);

// path-to-regexp v8: `*` and `:param?` are invalid, use `/*splat`
app.use("/api/*splat", notFound);
app.use(errorHandler);
