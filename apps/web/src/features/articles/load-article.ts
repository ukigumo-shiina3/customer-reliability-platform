import "server-only";
import { notFound } from "next/navigation";
import { graphql } from "@/gql";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";

const ArticleQuery = graphql(`
  query Article($id: ID!) {
    article(id: $id) {
      id
      title
      body
      category
      audience
      publishedAt
      updatedAt
      author {
        name
      }
      investigation {
        id
        title
      }
    }
  }
`);

export async function loadArticle(id: string) {
  try {
    return (await executeAsViewer(ArticleQuery, { id })).article;
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
