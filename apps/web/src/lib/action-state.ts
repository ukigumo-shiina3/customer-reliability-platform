import "server-only";
import { GraphQLRequestError } from "@/lib/graphql/execute";

export type ActionState = {
  status: "idle" | "success" | "error";
  message?: string;
};

/** Turns a failed API call into a message for the form. Anything unexpected is rethrown. */
export function toErrorState(error: unknown): ActionState {
  if (!(error instanceof GraphQLRequestError)) throw error;
  if (error.code) return { status: "error", message: error.message };

  console.error("API call failed:", error.message);
  return {
    status: "error",
    message:
      "システムに接続できませんでした。時間をおいてもう一度お試しください。",
  };
}
