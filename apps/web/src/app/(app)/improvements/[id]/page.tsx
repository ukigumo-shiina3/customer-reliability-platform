import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { ImprovementDetail } from "@/features/improvements/improvement-detail";

export const metadata: Metadata = { title: "改善施策" };

export default function ImprovementPage({
  params,
}: PageProps<"/improvements/[id]">) {
  return (
    <>
      <BackLink href="/improvements">改善</BackLink>
      <Suspense fallback={<Loading />}>
        <ImprovementDetail params={params} />
      </Suspense>
    </>
  );
}
