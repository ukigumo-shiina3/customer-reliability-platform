"use server";

import { CAUSES } from "@/features/improvements/labels";
import { graphql } from "@/gql";
import type { ActionState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";
import { readOption } from "@/lib/search-params";

const StartAgentRunMutation = graphql(`
  mutation StartAgentRun($inquiryId: ID!) {
    startAgentRun(inquiryId: $inquiryId) {
      id
    }
  }
`);

export async function startAgentRun(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  return runMutation(StartAgentRunMutation, {
    inquiryId: readField(form, "inquiryId"),
  });
}

const RateAgentRunMutation = graphql(`
  mutation RateAgentRun(
    $runId: ID!
    $helpful: Boolean!
    $cause: UnhelpfulCause
  ) {
    rateAgentRun(
      agentRunId: $runId
      helpful: $helpful
      unhelpfulCause: $cause
    ) {
      id
    }
  }
`);

export async function rateAgentRun(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  return runMutation(RateAgentRunMutation, {
    runId: readField(form, "runId"),
    helpful: readField(form, "helpful") === "1",
    cause: readOption(readField(form, "cause"), CAUSES),
  });
}
