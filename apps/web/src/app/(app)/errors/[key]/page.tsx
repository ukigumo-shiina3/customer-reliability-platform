import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { ErrorDetail } from "@/features/errors/error-detail";

export const metadata: Metadata = { title: "エラーの影響" };

export default function ErrorPage({ params }: PageProps<"/errors/[key]">) {
  return (
    <>
      <BackLink href="/errors">エラーの一覧</BackLink>
      <Suspense fallback={<Loading />}>
        <ErrorDetail params={params} />
      </Suspense>
    </>
  );
}
