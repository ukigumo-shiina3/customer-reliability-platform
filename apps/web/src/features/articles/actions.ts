"use server";

import { redirect } from "next/navigation";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { graphql } from "@/gql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { readOption } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { AUDIENCES } from "./labels";

const SaveArticleMutation = graphql(`
  mutation SaveArticle(
    $articleId: ID
    $investigationId: ID
    $title: String!
    $body: String!
    $category: InquiryCategory!
    $audience: ArticleAudience!
    $published: Boolean!
  ) {
    saveArticle(
      articleId: $articleId
      investigationId: $investigationId
      title: $title
      body: $body
      category: $category
      audience: $audience
      published: $published
    ) {
      id
    }
  }
`);

export async function saveArticle(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const category = readOption(readField(form, "category"), INQUIRY_CATEGORIES);
  const audience = readOption(readField(form, "audience"), AUDIENCES);
  if (!category || !audience) {
    return { status: "error", message: "種類と、使う範囲を選んでください。" };
  }

  let id: string;
  try {
    const { saveArticle } = await executeAsViewer(SaveArticleMutation, {
      articleId: readField(form, "articleId") || null,
      investigationId: readField(form, "investigationId") || null,
      title: readField(form, "title"),
      body: readField(form, "body"),
      category,
      audience,
      published: readField(form, "published") === "1",
    });
    id = saveArticle.id;
  } catch (error) {
    return toErrorState(error);
  }
  redirect(`/articles/${id}`);
}
