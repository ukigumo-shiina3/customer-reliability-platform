import type {
  ImprovementKind,
  ImprovementPriority,
  ImprovementStatus,
  UnhelpfulCause,
} from "@/gql/graphql";

export const KINDS: Record<ImprovementKind, string> = {
  FAQ: "FAQの追加",
  HELP_PAGE: "ヘルプページの改善",
  UI: "画面の改善",
  FEATURE: "機能の改善",
  PROMPT: "AIの指示文の改善",
  SEARCH: "検索の改善",
  ALERT: "監視・通知の追加",
  AUTOMATION: "定型業務の自動化",
};

export const PRIORITIES: Record<ImprovementPriority, string> = {
  HIGH: "高",
  MEDIUM: "中",
  LOW: "低",
};

export const STATUSES: Record<ImprovementStatus, string> = {
  PLANNED: "予定",
  IN_PROGRESS: "進行中",
  DONE: "実施済み",
  DROPPED: "取りやめ",
};

export const CAUSES: Record<UnhelpfulCause, string> = {
  KNOWLEDGE: "ナレッジがない",
  SEARCH: "記録はあるのに、AIが見つけていない",
  CUSTOMER_DATA: "顧客の情報が足りない",
  INQUIRY: "問い合わせの内容が足りない",
  JUDGEMENT: "AIの判断が間違っている",
  HUMAN_NEEDED: "人による対応が必要",
};
