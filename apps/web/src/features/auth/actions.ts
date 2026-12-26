"use server";

import { cookies, headers } from "next/headers";
import { redirect } from "next/navigation";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { execute, GraphQLRequestError } from "@/lib/graphql/execute";
import { clearSession, saveSession } from "@/lib/session";
import { SESSION_COOKIE } from "@/lib/session-cookie";

const LoginMutation = graphql(`
  mutation Login($emailAddress: String!, $password: String!) {
    login(emailAddress: $emailAddress, password: $password) {
      token
      expiresAt
    }
  }
`);

const LogoutMutation = graphql(`
  mutation Logout {
    logout
  }
`);

export async function login(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  try {
    // Lets the API limit attempts by where they come from, not by this server's address.
    const from = (await headers()).get("x-forwarded-for");
    const { login } = await execute(
      LoginMutation,
      {
        emailAddress: String(form.get("emailAddress") ?? ""),
        password: String(form.get("password") ?? ""),
      },
      undefined,
      from
        ? {
            "X-Forwarded-For": from,
            "X-Client-IP": from.split(",")[0].trim(),
          }
        : undefined,
    );
    await saveSession(login.token, login.expiresAt);
  } catch (error) {
    return toErrorState(error);
  }
  redirect("/");
}

export async function logout() {
  const token = (await cookies()).get(SESSION_COOKIE)?.value;
  try {
    if (token) await execute(LogoutMutation, {}, token);
  } catch (error) {
    if (!(error instanceof GraphQLRequestError)) throw error;
    // This browser is logged out regardless. An expired session needs nothing more.
    if (error.code !== "UNAUTHENTICATED") {
      console.error("session was not ended on the API:", error.message);
    }
  }
  await clearSession();
  redirect("/login");
}
