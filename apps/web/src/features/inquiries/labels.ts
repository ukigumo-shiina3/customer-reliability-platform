import type {
  InquiryCategory,
  InquiryFilter,
  InquiryStatus,
} from "@/gql/graphql";

export const INQUIRY_STATUSES: Record<
  InquiryStatus,
  { label: string; tone: string }
> = {
  OPEN: { label: "未対応", tone: "border-red-300 bg-red-50 text-red-800" },
  IN_PROGRESS: {
    label: "対応中",
    tone: "border-blue-300 bg-blue-50 text-blue-800",
  },
  WAITING: {
    label: "回答済み・確認待ち",
    tone: "border-amber-300 bg-amber-50 text-amber-900",
  },
  RESOLVED: {
    label: "解決",
    tone: "border-emerald-300 bg-emerald-50 text-emerald-800",
  },
  CLOSED: { label: "対応終了（確認なし）", tone: "text-muted-foreground" },
};

export const INQUIRY_FILTERS: Record<InquiryFilter, string> = {
  UNFINISHED: "終わっていないもの",
  OPEN: INQUIRY_STATUSES.OPEN.label,
  IN_PROGRESS: INQUIRY_STATUSES.IN_PROGRESS.label,
  WAITING: INQUIRY_STATUSES.WAITING.label,
  RESOLVED: INQUIRY_STATUSES.RESOLVED.label,
  CLOSED: INQUIRY_STATUSES.CLOSED.label,
};

export const INQUIRY_CATEGORIES: Record<InquiryCategory, string> = {
  HOW_TO: "操作方法",
  SETUP: "設定方法",
  DEFECT: "不具合",
  API: "API連携",
  DATA: "データの不一致",
  PERMISSION: "権限の設定",
  REQUEST: "機能の要望",
  DOCUMENTATION: "説明書・ヘルプ",
};
