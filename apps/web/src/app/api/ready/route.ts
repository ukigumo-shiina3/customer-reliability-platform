import { connection } from "next/server";
import { isApiReady } from "@/lib/graphql/execute";

/**
 * Whether the API answers. Asking also wakes it, where it sleeps while nobody uses it.
 * The login page asks, and .github/workflows/wake-demo.yml every morning.
 */
export async function GET() {
  await connection();
  return new Response(null, {
    status: (await isApiReady()) ? 204 : 503,
    headers: { "Cache-Control": "no-store" },
  });
}
