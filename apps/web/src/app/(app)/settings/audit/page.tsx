import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { AuditLogList } from "@/features/audit/audit-log-list";

export const metadata: Metadata = { title: "操作の記録" };

export default function AuditLogPage({
  searchParams,
}: PageProps<"/settings/audit">) {
  return (
    <>
      <BackLink href="/settings/members">メンバー</BackLink>
      <PageHeader
        title="操作の記録"
        description="誰が、いつ、何を変えたかの記録です。新しい順に表示し、あとから書き換えられません。"
      />
      <Suspense fallback={<Loading />}>
        <AuditLogList searchParams={searchParams} />
      </Suspense>
    </>
  );
}
