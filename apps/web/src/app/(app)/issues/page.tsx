import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { IssueList } from "@/features/issues/issue-list";

export const metadata: Metadata = { title: "顧客の課題" };

export default function IssuesPage({ searchParams }: PageProps<"/issues">) {
  return (
    <>
      <PageHeader
        title="顧客の課題"
        description="利用状況や問い合わせから、支援が必要と判断した顧客です。15分ごとに確認しています。"
      />
      <Suspense fallback={<Loading />}>
        <IssueList searchParams={searchParams} />
      </Suspense>
    </>
  );
}
