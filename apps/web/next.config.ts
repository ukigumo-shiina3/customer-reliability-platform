import type { NextConfig } from "next";
import { WAKE_URL } from "./src/lib/wake-url";

// Inline scripts are allowed because pages are partly prerendered, which rules out a nonce per
// request. Scripts from other sites, embedding and forms to other sites are refused.
const CONTENT_SECURITY_POLICY = [
  "default-src 'self'",
  `script-src 'self' 'unsafe-inline'${process.env.NODE_ENV === "development" ? " 'unsafe-eval'" : ""}`,
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: blob:",
  "font-src 'self'",
  `connect-src 'self'${WAKE_URL ? ` ${new URL(WAKE_URL).origin}` : ""}`,
  "object-src 'none'",
  "base-uri 'self'",
  "form-action 'self'",
  "frame-ancestors 'none'",
].join("; ");

const SECURITY_HEADERS = {
  "Content-Security-Policy": CONTENT_SECURITY_POLICY,
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": "same-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
  "Strict-Transport-Security": "max-age=31536000",
};

const nextConfig: NextConfig = {
  poweredByHeader: false,
  // Only the container image needs it; `next start` does not support it.
  output: process.env.NEXT_STANDALONE ? "standalone" : undefined,
  async headers() {
    const headers = Object.entries(SECURITY_HEADERS).map(([key, value]) => ({
      key,
      value,
    }));
    return [{ source: "/:path*", headers }];
  },
  cacheComponents: true,
  partialPrefetching: true,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
