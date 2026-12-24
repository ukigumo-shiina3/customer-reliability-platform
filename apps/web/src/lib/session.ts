import "server-only";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import type { TypedDocumentString } from "@/gql/graphql";
import { execute, GraphQLRequestError } from "@/lib/graphql/execute";
import { SESSION_COOKIE } from "@/lib/session-cookie";

export async function saveSession(token: string, expiresAt: string) {
  (await cookies()).set(SESSION_COOKIE, token, {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    path: "/",
    expires: new Date(expiresAt),
  });
}

export async function clearSession() {
  (await cookies()).delete(SESSION_COOKIE);
}

/**
 * Calls the API as the logged-in user, or sends them to the login page.
 * The API makes every access decision; nothing here is cached, so a logout or
 * role change takes effect on the next request.
 */
export async function executeAsViewer<TResult, TVariables>(
  document: TypedDocumentString<TResult, TVariables>,
  variables: TVariables,
): Promise<TResult> {
  const token = (await cookies()).get(SESSION_COOKIE)?.value;
  if (!token) redirect("/login");

  try {
    return await execute(document, variables, token);
  } catch (error) {
    if (
      error instanceof GraphQLRequestError &&
      error.code === "UNAUTHENTICATED"
    ) {
      redirect("/login");
    }
    throw error;
  }
}
