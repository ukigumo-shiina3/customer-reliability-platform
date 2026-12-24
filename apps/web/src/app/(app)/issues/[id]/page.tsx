import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { IssueDetail } from "@/features/issues/issue-detail";

export const metadata: Metadata = { title: "課題の詳細" };

export default function IssuePage({ params }: PageProps<"/issues/[id]">) {
  return (
    <>
      <BackLink href="/issues">課題の一覧</BackLink>
      <Suspense fallback={<Loading />}>
        <IssueDetail params={params} />
      </Suspense>
    </>
  );
}
