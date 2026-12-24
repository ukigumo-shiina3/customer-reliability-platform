"use server";

import { redirect } from "next/navigation";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";
import { readOption } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { INQUIRY_CATEGORIES } from "./labels";

const CreateInquiryMutation = graphql(`
  mutation CreateInquiry(
    $customerId: ID!
    $subject: String!
    $category: InquiryCategory!
    $requesterName: String!
    $body: String!
    $requestId: String
  ) {
    createInquiry(
      customerId: $customerId
      subject: $subject
      category: $category
      requesterName: $requesterName
      body: $body
      requestId: $requestId
    ) {
      id
    }
  }
`);

const ReplyMutation = graphql(`
  mutation ReplyToInquiry(
    $inquiryId: ID!
    $body: String!
    $internal: Boolean!
  ) {
    replyToInquiry(inquiryId: $inquiryId, body: $body, internal: $internal) {
      id
    }
  }
`);

const OrganizeMutation = graphql(`
  mutation OrganizeInquiry(
    $inquiryId: ID!
    $assigneeId: ID
    $category: InquiryCategory!
  ) {
    organizeInquiry(
      inquiryId: $inquiryId
      assigneeId: $assigneeId
      category: $category
    ) {
      id
    }
  }
`);

const CloseMutation = graphql(`
  mutation CloseInquiry($inquiryId: ID!, $reason: String!) {
    closeInquiry(inquiryId: $inquiryId, reason: $reason) {
      id
    }
  }
`);

const CHOOSE_CATEGORY: ActionState = {
  status: "error",
  message: "種類を選んでください。",
};

export async function createInquiry(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const category = readOption(readField(form, "category"), INQUIRY_CATEGORIES);
  if (!category) return CHOOSE_CATEGORY;

  let id: string;
  try {
    const { createInquiry } = await executeAsViewer(CreateInquiryMutation, {
      customerId: readField(form, "customerId"),
      subject: readField(form, "subject"),
      category,
      requesterName: readField(form, "requesterName"),
      body: readField(form, "body"),
      requestId: readField(form, "requestId"),
    });
    id = createInquiry.id;
  } catch (error) {
    return toErrorState(error);
  }
  redirect(`/inquiries/${id}`);
}

export async function replyToInquiry(_previous: ActionState, form: FormData) {
  return runMutation(ReplyMutation, {
    inquiryId: readField(form, "inquiryId"),
    body: readField(form, "body"),
    internal: readField(form, "kind") === "note",
  });
}

export async function organizeInquiry(_previous: ActionState, form: FormData) {
  const category = readOption(readField(form, "category"), INQUIRY_CATEGORIES);
  if (!category) return CHOOSE_CATEGORY;

  return runMutation(OrganizeMutation, {
    inquiryId: readField(form, "inquiryId"),
    assigneeId: readField(form, "assigneeId") || null,
    category,
  });
}

export async function closeInquiry(_previous: ActionState, form: FormData) {
  return runMutation(CloseMutation, {
    inquiryId: readField(form, "inquiryId"),
    reason: readField(form, "reason"),
  });
}

const EraseMessageMutation = graphql(`
  mutation EraseInquiryMessage($messageId: ID!) {
    eraseInquiryMessage(messageId: $messageId) {
      id
    }
  }
`);

export async function eraseMessage(_previous: ActionState, form: FormData) {
  return runMutation(EraseMessageMutation, {
    messageId: readField(form, "id"),
  });
}

const RenewLinkMutation = graphql(`
  mutation RenewRequesterLink($inquiryId: ID!) {
    renewRequesterLink(inquiryId: $inquiryId) {
      id
    }
  }
`);

export async function renewRequesterLink(
  _previous: ActionState,
  form: FormData,
) {
  return runMutation(RenewLinkMutation, {
    inquiryId: readField(form, "inquiryId"),
  });
}
