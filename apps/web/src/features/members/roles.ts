import type { MemberRole } from "@/gql/graphql";

export const ROLES: Record<MemberRole, { label: string; description: string }> =
  {
    VIEWER: { label: "閲覧者", description: "情報を見ることだけができます" },
    CS: {
      label: "CS",
      description: "顧客対応を行う、カスタマーサポート・サクセスの担当者です",
    },
    CRE: {
      label: "CRE",
      description: "技術的な調査と運用操作を行う担当者です",
    },
    ADMIN: {
      label: "管理者",
      description: "メンバーの役割の変更を含め、すべての操作ができます",
    },
  };

export const ROLE_ORDER: MemberRole[] = ["VIEWER", "CS", "CRE", "ADMIN"];

export function isMemberRole(value: unknown): value is MemberRole {
  return typeof value === "string" && Object.hasOwn(ROLES, value);
}
