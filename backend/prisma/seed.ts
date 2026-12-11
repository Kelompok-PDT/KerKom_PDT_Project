import { copyFile, mkdir } from "node:fs/promises";
import { dirname, extname, join } from "node:path";
import { fileURLToPath } from "node:url";
import bcrypt from "bcrypt";

import { env } from "../src/config/env.js";
import { prisma } from "../src/db/prisma.js";

const backendRoot = join(dirname(fileURLToPath(import.meta.url)), "..");
const assetRoot = join(backendRoot, "..", "assets", "products");
const uploadRoot = join(backendRoot, "uploads", "products");

const products = [
  {
    slug: "wish-me-luck-tee",
    name: "Wish Me Luck Tee",
    description: "Black heavyweight tee. Distorted 'Wish Me Luck' print with the angel mark on the chest.",
    price: 149000,
    collection: "Drop 01",
    sizes: ["M", "L", "XL"],
    sources: ["/front/1-IMG_5514.JPG.jpeg", "/back/1-IMG_5518.JPG.jpeg"],
    sortOrder: 0,
  },
  {
    slug: "i-aint-faking-tee",
    name: "I Ain't Faking Tee",
    description: "Black heavyweight tee. Lilac burst with 'I Ain't Faking With No Trend' across the back.",
    price: 149000,
    collection: "Drop 01",
    sizes: ["M", "L", "XL"],
    sources: ["/front/2-IMG_5519.JPG.jpeg", "/back/2-IMG_5516.JPG.jpeg"],
    sortOrder: 1,
  },
];

await mkdir(uploadRoot, { recursive: true });

for (const { sources, ...product } of products) {
  const images: string[] = [];

  for (const [index, source] of sources.entries()) {
    const filename = `${product.slug}-${index === 0 ? "front" : "back"}${extname(source)}`;
    await copyFile(join(assetRoot, source), join(uploadRoot, filename));
    images.push(`/uploads/products/${filename}`);
  }

  await prisma.product.upsert({
    where: { slug: product.slug },
    update: { ...product, images },
    create: { ...product, images },
  });
}

// Seed admin. bcrypt reads 72 bytes at most, so refuse a longer password
// instead of silently hashing a truncated one.
if (Buffer.byteLength(env.adminPassword, "utf8") < 8) {
  throw new Error("ADMIN_PASSWORD must be at least 8 characters");
}
if (Buffer.byteLength(env.adminPassword, "utf8") > 72) {
  throw new Error("ADMIN_PASSWORD must be 72 bytes or fewer");
}
const passwordHash = await bcrypt.hash(env.adminPassword, 10);

await prisma.admin.upsert({
  where: { email: env.adminEmail },
  update: { passwordHash },
  create: { email: env.adminEmail, passwordHash },
});

// One login only: a previous seed's default must not survive a credential change.
await prisma.admin.deleteMany({ where: { email: { not: env.adminEmail } } });

await prisma.$disconnect();
console.log(`seeded ${products.length} products and admin ${env.adminEmail}`);
