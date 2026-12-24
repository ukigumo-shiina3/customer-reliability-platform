import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { ImprovementList } from "@/features/improvements/improvement-list";

export const metadata: Metadata = { title: "改善" };

export default function ImprovementsPage() {
  return (
    <>
      <PageHeader
        title="改善"
        description="多い問い合わせの原因をなくすための施策と、その前後の変化です。"
      />
      <Suspense fallback={<Loading />}>
        <ImprovementList />
      </Suspense>
    </>
  );
}
