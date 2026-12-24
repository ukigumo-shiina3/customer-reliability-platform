import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { NewImprovement } from "@/features/improvements/improvement-detail";

export const metadata: Metadata = { title: "施策を立てる" };

export default function NewImprovementPage() {
  return (
    <>
      <BackLink href="/improvements">改善</BackLink>
      <PageHeader title="施策を立てる" />
      <Suspense fallback={<Loading />}>
        <NewImprovement />
      </Suspense>
    </>
  );
}
