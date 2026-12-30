import { connection } from "next/server";
import { askApi } from "@/lib/graphql/execute";

/**
 * Whether the API answers. Asking also starts it, where it stops while nobody uses it.
 * The login page asks, and .github/workflows/wake-demo.yml every morning.
 */
export async function GET() {
  await connection();
  const status = await askApi();
  return new Response(null, {
    status: status === 200 ? 204 : 503,
    // The API's own answer, for finding out why it does not start.
    headers: { "Cache-Control": "no-store", "X-Api-Status": `${status}` },
  });
}
