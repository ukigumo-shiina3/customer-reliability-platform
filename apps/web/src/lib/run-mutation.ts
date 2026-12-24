import "server-only";
import { refresh } from "next/cache";
import type { TypedDocumentString } from "@/gql/graphql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { executeAsViewer } from "@/lib/session";

/** For a form on the page it changes: runs the mutation and shows the page's new state. */
export async function runMutation<TResult, TVariables>(
  document: TypedDocumentString<TResult, TVariables>,
  variables: TVariables,
): Promise<ActionState> {
  try {
    await executeAsViewer(document, variables);
  } catch (error) {
    return toErrorState(error);
  }
  refresh();
  return { status: "success" };
}
