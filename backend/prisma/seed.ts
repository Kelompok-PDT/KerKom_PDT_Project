import { copyFile, mkdir } from "node:fs/promises";
import { dirname, extname, join } from "node:path";
import { fileURLToPath } from "node:url";
import bcrypt from "bcrypt";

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

// Seed admin
const adminEmail = process.env.ADMIN_EMAIL ?? "admin@hellomonday.local";
const adminPassword = process.env.ADMIN_PASSWORD ?? "Admin123";
const passwordHash = await bcrypt.hash(adminPassword, 10);

await prisma.admin.upsert({
  where: { email: adminEmail },
  update: { passwordHash },
  create: { email: adminEmail, passwordHash },
});

await prisma.$disconnect();
console.log(`seeded ${products.length} products`);
