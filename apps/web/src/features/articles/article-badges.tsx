import { Badge } from "@/components/ui/badge";
import type { ArticleAudience } from "@/gql/graphql";
import { AUDIENCES } from "./labels";

type Props = { audience: ArticleAudience; publishedAt?: string | null };

export function ArticleBadges({ audience, publishedAt }: Props) {
  return (
    <>
      <Badge
        variant="outline"
        className={
          audience === "CUSTOMER"
            ? "border-emerald-300 bg-emerald-50 text-emerald-800"
            : "border-amber-300 bg-amber-50 text-amber-900"
        }
      >
        {AUDIENCES[audience]}
      </Badge>
      {!publishedAt && <Badge variant="outline">下書き</Badge>}
    </>
  );
}
