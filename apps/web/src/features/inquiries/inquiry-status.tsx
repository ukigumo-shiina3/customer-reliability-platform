import { Badge } from "@/components/ui/badge";
import type { InquiryStatus } from "@/gql/graphql";
import { INQUIRY_STATUSES } from "./labels";

export function InquiryStatusBadge({ status }: { status: InquiryStatus }) {
  const { label, tone } = INQUIRY_STATUSES[status];
  return (
    <Badge variant="outline" className={tone}>
      {label}
    </Badge>
  );
}
