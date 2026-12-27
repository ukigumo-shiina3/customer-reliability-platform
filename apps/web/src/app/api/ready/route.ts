import { connection } from "next/server";
import { isApiReady } from "@/lib/graphql/execute";

/**
 * Whether the API answers. Asking also wakes it, where it sleeps while nobody uses it.
 * Vercel asks once a day after 04:00 in Japan (vercel.json), so that the API replaces the demo
 * data then, and not while the first visitor of the day waits.
 */
export async function GET() {
  await connection();
  return new Response(null, {
    status: (await isApiReady()) ? 204 : 503,
    headers: { "Cache-Control": "no-store" },
  });
}
