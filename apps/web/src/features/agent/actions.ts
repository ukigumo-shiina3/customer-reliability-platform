"use server";

import { graphql } from "@/gql";
import type { ActionState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";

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
