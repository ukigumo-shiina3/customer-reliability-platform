"use server";

import { refresh } from "next/cache";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { readField } from "@/lib/form-data";
import { runMutation } from "@/lib/run-mutation";
import { executeAsViewer } from "@/lib/session";
import { isMemberRole } from "./roles";

const UpdateMemberRoleMutation = graphql(`
  mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {
    updateMemberRole(memberId: $memberId, role: $role) {
      id
      role
    }
  }
`);

export async function updateMemberRole(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const memberId = String(form.get("memberId") ?? "");
  const role = form.get("role");
  if (!isMemberRole(role)) {
    return { status: "error", message: "役割を選び直してください。" };
  }

  try {
    await executeAsViewer(UpdateMemberRoleMutation, { memberId, role });
  } catch (error) {
    // Lets the redirect to the login page through.
    if (!(error instanceof GraphQLRequestError)) throw error;
    return toErrorState(error);
  }
  refresh();
  return { status: "success" };
}

const UpdateMemberAccessMutation = graphql(`
  mutation UpdateMemberAccess($memberId: ID!, $active: Boolean!) {
    updateMemberAccess(memberId: $memberId, active: $active) {
      id
    }
  }
`);

export async function updateMemberAccess(
  _previous: ActionState,
  form: FormData,
) {
  return runMutation(UpdateMemberAccessMutation, {
    memberId: readField(form, "memberId"),
    active: readField(form, "active") === "1",
  });
}
