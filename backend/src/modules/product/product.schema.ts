import { z } from "zod";

// Only the upload endpoint writes here, so the name is known to be safe.
const imagePath = z
  .string()
  .trim()
  .regex(/^\/uploads\/products\/[A-Za-z0-9][A-Za-z0-9._-]*$/, "Path gambar tidak valid.");

const externalUrl = z
  .string()
  .trim()
  .max(2000, "Link terlalu panjang.")
  .regex(/^https?:\/\//i, "Link harus diawali http:// atau https://.");

export const productInputSchema = z.object({
  name: z.string().trim().min(1, "Nama wajib diisi.").max(200, "Nama terlalu panjang."),
  slug: z
    .string()
    .trim()
    .max(200, "Slug terlalu panjang.")
    .regex(
      /^[a-z0-9]+(-[a-z0-9]+)*$/,
      "Slug hanya huruf kecil, angka, dan tanda hubung.",
    ),
  description: z.string().trim().max(5000, "Deskripsi terlalu panjang.").nullable().optional(),
  price: z
    .number()
    .int("Harga harus angka bulat.")
    .min(0, "Harga tidak boleh negatif.")
    .max(1_000_000_000, "Harga terlalu besar."),
  collection: z
    .string()
    .trim()
    .min(1, "Koleksi wajib diisi.")
    .max(100, "Koleksi terlalu panjang."),
  sizes: z
    .array(z.enum(["XS", "S", "M", "L", "XL", "XXL"]))
    .min(1, "Pilih minimal satu ukuran."),
  images: z
    .array(imagePath)
    .min(1, "Tambahkan minimal satu gambar.")
    .max(8, "Maksimal 8 gambar."),
  shopeeUrl: externalUrl.nullable().optional(),
  tokopediaUrl: externalUrl.nullable().optional(),
  isActive: z.boolean().optional(),
  sortOrder: z.number().int().min(0).max(1_000_000).optional(),
});

export type ProductInput = z.infer<typeof productInputSchema>;

/** The column values a create or update writes. */
export function productData(input: ProductInput) {
  return {
    name: input.name,
    slug: input.slug,
    description: input.description || null,
    price: input.price,
    collection: input.collection,
    sizes: input.sizes,
    images: input.images,
    shopeeUrl: input.shopeeUrl || null,
    tokopediaUrl: input.tokopediaUrl || null,
    isActive: input.isActive ?? true,
    sortOrder: input.sortOrder ?? 0,
  };
}

/** Prisma @unique (P2002) / record-not-found (P2025) without importing the client class. */
export function prismaCode(error: unknown): string | undefined {
  if (typeof error !== "object" || error === null || !("code" in error)) return undefined;
  const code = (error as { code?: unknown }).code;
  return typeof code === "string" ? code : undefined;
}
