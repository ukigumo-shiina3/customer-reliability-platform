"use server";

import { redirect } from "next/navigation";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";
import { readOption } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { RECORDABLE_KINDS } from "./labels";

const StartMutation = graphql(`
  mutation StartInvestigation(
    $inquiryId: ID
    $customerId: ID
    $title: String
    $requestId: String
  ) {
    startInvestigation(
      inquiryId: $inquiryId
      customerId: $customerId
      title: $title
      requestId: $requestId
    ) {
      id
    }
  }
`);

const RecordMutation = graphql(`
  mutation RecordInvestigationEntry(
    $investigationId: ID!
    $kind: RecordableEntryKind!
    $body: String!
  ) {
    recordInvestigationEntry(
      investigationId: $investigationId
      kind: $kind
      body: $body
    ) {
      id
    }
  }
`);

const HandOverMutation = graphql(`
  mutation HandOverInvestigation(
    $investigationId: ID!
    $toMemberId: ID!
    $body: String!
  ) {
    handOverInvestigation(
      investigationId: $investigationId
      toMemberId: $toMemberId
      body: $body
    ) {
      id
    }
  }
`);

const ConcludeMutation = graphql(`
  mutation ConcludeInvestigation(
    $investigationId: ID!
    $cause: String!
    $remedy: String!
    $prevention: String
  ) {
    concludeInvestigation(
      investigationId: $investigationId
      cause: $cause
      remedy: $remedy
      prevention: $prevention
    ) {
      id
    }
  }
`);

const ReopenMutation = graphql(`
  mutation ReopenInvestigation($investigationId: ID!, $reason: String!) {
    reopenInvestigation(investigationId: $investigationId, reason: $reason) {
      id
    }
  }
`);

/** Starts from an inquiry, or from a customer with a title. */
export async function startInvestigation(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const inquiryId = readField(form, "inquiryId");
  let id: string;
  try {
    const { startInvestigation } = await executeAsViewer(
      StartMutation,
      inquiryId
        ? { inquiryId }
        : {
            customerId: readField(form, "customerId"),
            title: readField(form, "title"),
            requestId: readField(form, "requestId"),
          },
    );
    id = startInvestigation.id;
  } catch (error) {
    return toErrorState(error);
  }
  redirect(`/investigations/${id}`);
}

export async function recordEntry(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const kind = readOption(readField(form, "kind"), RECORDABLE_KINDS);
  if (!kind) return { status: "error", message: "種類を選んでください。" };

  return runMutation(RecordMutation, {
    investigationId: readField(form, "investigationId"),
    kind,
    body: readField(form, "body"),
  });
}

export async function handOver(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const toMemberId = readField(form, "toMemberId");
  if (!toMemberId) {
    return { status: "error", message: "引き継ぐ相手を選んでください。" };
  }
  return runMutation(HandOverMutation, {
    investigationId: readField(form, "investigationId"),
    toMemberId,
    body: readField(form, "body"),
  });
}

export async function conclude(_previous: ActionState, form: FormData) {
  return runMutation(ConcludeMutation, {
    investigationId: readField(form, "investigationId"),
    cause: readField(form, "cause"),
    remedy: readField(form, "remedy"),
    prevention: readField(form, "prevention"),
  });
}

export async function reopen(_previous: ActionState, form: FormData) {
  return runMutation(ReopenMutation, {
    investigationId: readField(form, "investigationId"),
    reason: readField(form, "reason"),
  });
}

const EraseEntryMutation = graphql(`
  mutation EraseInvestigationEntry($entryId: ID!) {
    eraseInvestigationEntry(entryId: $entryId) {
      id
    }
  }
`);

export async function eraseEntry(_previous: ActionState, form: FormData) {
  return runMutation(EraseEntryMutation, { entryId: readField(form, "id") });
}
