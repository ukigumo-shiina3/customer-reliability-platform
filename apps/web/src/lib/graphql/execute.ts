import "server-only";
import { unstable_rethrow } from "next/navigation";
import type { TypedDocumentString } from "@/gql/graphql";

// Vercel sets API_SERVICE_URL (vercel.json). API_INTERNAL_URL overrides it, to use another API.
const API_URL = (
  process.env.API_INTERNAL_URL ??
  process.env.API_SERVICE_URL ??
  "http://localhost:3001"
).replace(/\/$/, "");
const TIMEOUT_MS = 10_000;
const READY_TIMEOUT_MS = 8_000;
// Tells the API that a request comes from this app, where the API can be reached by anyone.
const WEB_TOKEN = process.env.WEB_TOKEN;

/**
 * `code` is set only for errors the API reports on purpose; their message is
 * written for the user. Without a code, the message is for logs.
 */
export class GraphQLRequestError extends Error {
  readonly code?: string;

  constructor(message: string, options?: ErrorOptions & { code?: string }) {
    super(message, options);
    this.name = "GraphQLRequestError";
    this.code = options?.code;
  }
}

type ResponseBody<TResult> = {
  data?: TResult;
  errors?: { message: string; extensions?: { code?: string } }[];
};

/** The status of the API's answer. A server that sleeps gives none in time, or an error. */
export async function askApi(): Promise<number | "none"> {
  try {
    const response = await fetch(`${API_URL}/up`, {
      signal: AbortSignal.timeout(READY_TIMEOUT_MS),
    });
    return response.status;
  } catch {
    return "none";
  }
}

/** Calls the Rails API from the server. Any failure throws GraphQLRequestError. */
export async function execute<TResult, TVariables>(
  document: TypedDocumentString<TResult, TVariables>,
  variables: TVariables,
  token?: string,
  headers?: Record<string, string>,
): Promise<TResult> {
  let response: Response;
  try {
    response = await fetch(`${API_URL}/graphql`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        ...(WEB_TOKEN && { "X-Web-Token": WEB_TOKEN }),
        ...headers,
        ...(token && { Authorization: `Bearer ${token}` }),
      },
      body: JSON.stringify({ query: document.toString(), variables }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
  } catch (cause) {
    // Next.js cancels calls when a prefetch is done. That is not a failure of the API.
    unstable_rethrow(cause);
    throw new GraphQLRequestError("API is unreachable", { cause });
  }

  if (!response.ok) {
    throw new GraphQLRequestError(`API responded with ${response.status}`);
  }

  const { data, errors }: ResponseBody<TResult> = await response.json();
  // Partial data is treated as failure: showing it could hide missing customer signals.
  if (errors?.length || !data) {
    throw new GraphQLRequestError(
      errors?.map((error) => error.message).join("; ") ?? "Empty response",
      { code: errors?.[0]?.extensions?.code },
    );
  }
  return data;
}
