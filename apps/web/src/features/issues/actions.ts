"use server";

import { refresh } from "next/cache";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { readOption } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { HANDLING_STATUSES } from "./labels";

const HandleIssueMutation = graphql(`
  mutation HandleIssue(
    $issueId: ID!
    $status: IssueHandlingStatus!
    $assigneeId: ID
    $outcome: String
  ) {
    handleIssue(
      issueId: $issueId
      status: $status
      assigneeId: $assigneeId
      outcome: $outcome
    ) {
      id
    }
  }
`);

export async function handleIssue(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const status = readOption(readField(form, "status"), HANDLING_STATUSES);
  if (!status) return { status: "error", message: "状況を選んでください。" };

  try {
    await executeAsViewer(HandleIssueMutation, {
      issueId: readField(form, "issueId"),
      status,
      assigneeId: readField(form, "assigneeId") || null,
      outcome: readField(form, "outcome"),
    });
  } catch (error) {
    return toErrorState(error);
  }
  refresh();
  return { status: "success" };
}
