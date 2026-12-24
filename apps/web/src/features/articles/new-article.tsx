import { notFound } from "next/navigation";
import { graphql } from "@/gql";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { readText, type SearchParams } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { ArticleForm } from "./article-form";

const ArticleSourceQuery = graphql(`
  query ArticleSource($id: ID!) {
    investigation(id: $id) {
      id
      title
      cause
      remedy
      inquiry {
        category
      }
    }
  }
`);

/** An empty form, or one that begins with the conclusion of an investigation. */
export async function NewArticle({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const id = readText((await searchParams).investigation);
  if (!id) return <ArticleForm />;

  const investigation = await loadSource(id);
  return (
    <ArticleForm
      investigationId={investigation.id}
      title={investigation.title}
      body={`原因\n${investigation.cause ?? ""}\n\n対応\n${investigation.remedy ?? ""}`}
      category={investigation.inquiry?.category}
    />
  );
}

async function loadSource(id: string) {
  try {
    return (await executeAsViewer(ArticleSourceQuery, { id })).investigation;
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
