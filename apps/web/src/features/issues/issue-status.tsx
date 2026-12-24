import { Badge } from "@/components/ui/badge";
import type { IssueStatus } from "@/gql/graphql";
import { ISSUE_STATUSES } from "./labels";

export function IssueStatusBadge({ status }: { status: IssueStatus }) {
  const { label, tone } = ISSUE_STATUSES[status];
  return (
    <Badge variant="outline" className={tone}>
      {label}
    </Badge>
  );
}
