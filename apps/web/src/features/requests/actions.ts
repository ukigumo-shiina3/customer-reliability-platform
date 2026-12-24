"use server";

import { graphql } from "@/gql";
import type { ActionState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";

const RerunJobMutation = graphql(`
  mutation RerunJob($eventId: ID!, $reason: String!) {
    rerunJob(eventId: $eventId, reason: $reason) {
      id
    }
  }
`);

export async function rerunJob(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  if (readField(form, "confirmed") !== "1") {
    return {
      status: "error",
      message: "内容を確認して、チェックを入れてください。",
    };
  }
  return runMutation(RerunJobMutation, {
    eventId: readField(form, "eventId"),
    reason: readField(form, "reason"),
  });
}
