import type { ArticleAudience } from "@/gql/graphql";

export const AUDIENCES: Record<ArticleAudience, string> = {
  INTERNAL: "社内だけで使う",
  CUSTOMER: "顧客に伝えてよい",
};
