import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { AiReport } from "@/features/agent/ai-report";

export const metadata: Metadata = { title: "AIの評価" };

export default function AiPage({ searchParams }: PageProps<"/ai">) {
  return (
    <>
      <PageHeader
        title="AIの評価"
        description="AIの対応が期待どおりか、どれだけ使ったかを確かめます。"
      />
      <Suspense fallback={<Loading />}>
        <AiReport searchParams={searchParams} />
      </Suspense>
    </>
  );
}
