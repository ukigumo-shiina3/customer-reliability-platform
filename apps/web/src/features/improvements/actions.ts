"use server";

import { redirect } from "next/navigation";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { readOption } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { KINDS, PRIORITIES, STATUSES } from "./labels";

const SaveImprovementMutation = graphql(`
  mutation SaveImprovement(
    $improvementId: ID
    $title: String!
    $kind: ImprovementKind!
    $priority: ImprovementPriority!
    $status: ImprovementStatus!
    $category: InquiryCategory!
    $keyword: String
    $expectedEffect: String!
    $result: String
    $doneOn: ISO8601Date
    $assigneeId: ID
  ) {
    saveImprovement(
      improvementId: $improvementId
      title: $title
      kind: $kind
      priority: $priority
      status: $status
      category: $category
      keyword: $keyword
      expectedEffect: $expectedEffect
      result: $result
      doneOn: $doneOn
      assigneeId: $assigneeId
    ) {
      id
    }
  }
`);

export async function saveImprovement(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const kind = readOption(readField(form, "kind"), KINDS);
  const priority = readOption(readField(form, "priority"), PRIORITIES);
  const status = readOption(readField(form, "status"), STATUSES);
  const category = readOption(readField(form, "category"), INQUIRY_CATEGORIES);
  if (!kind || !priority || !status || !category) {
    return {
      status: "error",
      message: "施策の種類と、対象の問い合わせの種類を選んでください。",
    };
  }

  let id: string;
  try {
    const { saveImprovement } = await executeAsViewer(SaveImprovementMutation, {
      improvementId: readField(form, "improvementId") || null,
      title: readField(form, "title"),
      kind,
      priority,
      status,
      category,
      keyword: readField(form, "keyword") || null,
      expectedEffect: readField(form, "expectedEffect"),
      result: readField(form, "result") || null,
      doneOn: readField(form, "doneOn") || null,
      assigneeId: readField(form, "assigneeId") || null,
    });
    id = saveImprovement.id;
  } catch (error) {
    return toErrorState(error);
  }
  redirect(`/improvements/${id}`);
}
