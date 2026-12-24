import {
  CircleCheckIcon,
  CircleDashedIcon,
  CirclePauseIcon,
  ClockIcon,
} from "lucide-react";
import { Badge } from "@/components/ui/badge";
import type { DataStatus } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";

export const DATA_STATUSES = {
  FRESH: { label: "受信中", icon: CircleCheckIcon, tone: "text-emerald-800" },
  DELAYED: {
    label: "受信が遅れています",
    icon: ClockIcon,
    tone: "text-amber-800",
  },
  STOPPED: {
    label: "受信が止まっています",
    icon: CirclePauseIcon,
    tone: "text-amber-800",
  },
  WAITING: {
    label: "まだ受信していません",
    icon: CircleDashedIcon,
    tone: "text-amber-800",
  },
} satisfies Record<DataStatus, unknown>;

export function DataStatusBadge({ status }: { status: DataStatus }) {
  const { label, icon: Icon, tone } = DATA_STATUSES[status];
  return (
    <Badge variant="outline" className={tone}>
      <Icon aria-hidden="true" />
      {label}
    </Badge>
  );
}

type Props = { status: DataStatus; lastReceivedAt?: string | null };

/** Says that the figures on the page are old, and why that matters. */
export function StaleDataNotice({ status, lastReceivedAt }: Props) {
  if (status === "FRESH") return null;
  return (
    <div
      role="note"
      className="mb-6 rounded-xl border border-amber-300 bg-amber-50 p-4 leading-7"
    >
      <p className="font-semibold">この顧客の現在の状態は判断できません</p>
      <p>
        {lastReceivedAt
          ? `利用データが${formatDateTime(lastReceivedAt)}から届いていません。`
          : "利用データがまだ届いていません。"}
        ログインやエラーが少なく見えても、使われていないとは限りません。
      </p>
    </div>
  );
}
