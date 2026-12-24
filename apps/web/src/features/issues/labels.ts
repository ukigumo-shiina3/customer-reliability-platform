import type {
  IssueFilter,
  IssueHandlingStatus,
  IssueKind,
  IssueStatus,
} from "@/gql/graphql";

export const ISSUE_STATUSES: Record<
  IssueStatus,
  { label: string; tone: string }
> = {
  OPEN: { label: "未対応", tone: "border-red-300 bg-red-50 text-red-800" },
  IN_PROGRESS: {
    label: "対応中",
    tone: "border-blue-300 bg-blue-50 text-blue-800",
  },
  DONE: {
    label: "対応済み",
    tone: "border-emerald-300 bg-emerald-50 text-emerald-800",
  },
  DISMISSED: { label: "対応不要", tone: "text-muted-foreground" },
  CLEARED: { label: "自然に解消", tone: "text-muted-foreground" },
};

export const HANDLING_STATUSES: Record<IssueHandlingStatus, string> = {
  OPEN: "未対応",
  IN_PROGRESS: "対応中",
  DONE: "対応済み",
  DISMISSED: "対応不要",
};

export const ISSUE_FILTERS: Record<IssueFilter, string> = {
  UNFINISHED: "終わっていないもの",
  OPEN: ISSUE_STATUSES.OPEN.label,
  IN_PROGRESS: ISSUE_STATUSES.IN_PROGRESS.label,
  DONE: ISSUE_STATUSES.DONE.label,
  DISMISSED: ISSUE_STATUSES.DISMISSED.label,
  CLEARED: ISSUE_STATUSES.CLEARED.label,
};

/** For the filter. Elsewhere, use the title that comes with the issue. */
export const ISSUE_KINDS: Record<IssueKind, string> = {
  NO_RECENT_LOGIN: "ログインが途絶えている",
  ONBOARDING_STALLED: "初期設定が終わっていない",
  USAGE_DECLINING: "利用が減っている",
  API_FAILING: "APIの失敗が多い",
  BATCH_FAILING: "処理が失敗したままになっている",
  REPEATED_INQUIRIES: "同じ種類の問い合わせが続いている",
  UNRESOLVED_INQUIRY: "問い合わせが長く解決していない",
};
