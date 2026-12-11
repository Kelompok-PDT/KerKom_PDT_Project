import "dotenv/config";

/**
 * Reads one variable. A production process must be given every secret; the
 * development fallbacks exist so a fresh clone can run without a JWT file.
 */
function read(name: string, value: string | undefined, devFallback?: string): string {
  if (value) return value;
  if (devFallback !== undefined && process.env.NODE_ENV !== "production") return devFallback;
  throw new Error(`${name} is not set`);
}

export const env = {
  databaseUrl: read("DATABASE_URL", process.env.DATABASE_URL),
  port: Number(process.env.PORT ?? 3000),
  isProduction: process.env.NODE_ENV === "production",
  jwtSecret: read("JWT_SECRET", process.env.JWT_SECRET, "dev-only-jwt-secret"),
  adminEmail: read("ADMIN_EMAIL", process.env.ADMIN_EMAIL, "admin123"),
  adminPassword: read("ADMIN_PASSWORD", process.env.ADMIN_PASSWORD, "87654321"),
};
