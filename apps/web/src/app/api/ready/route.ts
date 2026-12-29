import { connection } from "next/server";
import { askApi } from "@/lib/graphql/execute";
import { WAKE_URL } from "@/lib/wake-url";

/** Whether the API answers and, while it does not, where the browser can wake it. */
export async function GET() {
  await connection();
  const status = await askApi();
  // The API's own answer, for finding out why it stays asleep.
  const headers = { "Cache-Control": "no-store", "X-Api-Status": `${status}` };
  if (status === 200) return new Response(null, { status: 204, headers });
  return Response.json({ wakeUrl: WAKE_URL }, { status: 503, headers });
}
