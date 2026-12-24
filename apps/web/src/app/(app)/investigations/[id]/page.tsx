import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { InvestigationDetail } from "@/features/investigations/investigation-detail";

export const metadata: Metadata = { title: "調査の詳細" };

export default function InvestigationPage({
  params,
}: PageProps<"/investigations/[id]">) {
  return (
    <>
      <BackLink href="/investigations">調査の一覧</BackLink>
      <Suspense fallback={<Loading />}>
        <InvestigationDetail params={params} />
      </Suspense>
    </>
  );
}
