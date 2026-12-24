import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { DetectionSettings } from "@/features/detection/detection-settings";

export const metadata: Metadata = { title: "課題を見つける条件" };

export default function DetectionPage() {
  return (
    <>
      <PageHeader
        title="課題を見つける条件"
        description="どのようなときに「支援が必要」と判断するかの基準です。"
      />
      <Suspense fallback={<Loading />}>
        <DetectionSettings />
      </Suspense>
    </>
  );
}
