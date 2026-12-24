import "server-only";
import type { TypedDocumentString } from "@/gql/graphql";

const API_URL = process.env.API_INTERNAL_URL ?? "http://localhost:3001";
const TIMEOUT_MS = 10_000;

export class GraphQLRequestError extends Error {
  constructor(message: string, options?: ErrorOptions) {
    super(message, options);
    this.name = "GraphQLRequestError";
  }
}

/** Runs a query against the Rails API from the server. Any failure throws GraphQLRequestError. */
export async function execute<TResult, TVariables>(
  document: TypedDocumentString<TResult, TVariables>,
  ...[variables]: TVariables extends Record<string, never> ? [] : [TVariables]
): Promise<TResult> {
  let response: Response;
  try {
    response = await fetch(`${API_URL}/graphql`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ query: document.toString(), variables }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
  } catch (cause) {
    throw new GraphQLRequestError("API is unreachable", { cause });
  }

  if (!response.ok) {
    throw new GraphQLRequestError(`API responded with ${response.status}`);
  }

  const body: { data?: TResult; errors?: { message: string }[] } =
    await response.json();
  // Partial data is treated as failure: showing it could hide missing customer signals.
  if (body.errors?.length || !body.data) {
    throw new GraphQLRequestError(
      body.errors?.map((e) => e.message).join("; ") ?? "Empty response",
    );
  }
  return body.data;
}
