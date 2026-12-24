"use server";

import { graphql } from "@/gql";
import type { ActionState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";
import { readOption } from "@/lib/search-params";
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

  return runMutation(HandleIssueMutation, {
    issueId: readField(form, "issueId"),
    status,
    assigneeId: readField(form, "assigneeId") || null,
    outcome: readField(form, "outcome"),
  });
}
