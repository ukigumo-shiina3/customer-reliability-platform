import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { InvestigationList } from "@/features/investigations/investigation-list";

export const metadata: Metadata = { title: "調査" };

export default function InvestigationsPage({
  searchParams,
}: PageProps<"/investigations">) {
  return (
    <>
      <PageHeader
        title="調査"
        description="問い合わせや失敗の原因を調べた記録です。"
      />
      <Suspense fallback={<Loading />}>
        <InvestigationList searchParams={searchParams} />
      </Suspense>
    </>
  );
}
