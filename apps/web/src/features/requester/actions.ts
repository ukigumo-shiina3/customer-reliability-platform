"use server";

import { refresh } from "next/cache";
import { graphql } from "@/gql";
import type { TypedDocumentString } from "@/gql/graphql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { execute } from "@/lib/graphql/execute";

const RequesterReplyMutation = graphql(`
  mutation RequesterReply($token: String!, $body: String!) {
    requesterReply(token: $token, body: $body) {
      status
    }
  }
`);

const RequesterConfirmMutation = graphql(`
  mutation RequesterConfirm($token: String!) {
    requesterConfirm(token: $token) {
      status
    }
  }
`);

export async function sendReply(_previous: ActionState, form: FormData) {
  return update(RequesterReplyMutation, {
    token: readField(form, "token"),
    body: readField(form, "body"),
  });
}

export async function confirmResolved(_previous: ActionState, form: FormData) {
  return update(RequesterConfirmMutation, { token: readField(form, "token") });
}

// Never as a logged-in user, even if staff open the page: the link decides the access.
async function update<TResult, TVariables>(
  document: TypedDocumentString<TResult, TVariables>,
  variables: TVariables,
): Promise<ActionState> {
  try {
    await execute(document, variables);
  } catch (error) {
    return toErrorState(error);
  }
  refresh();
  return { status: "success" };
}
