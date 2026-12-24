import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { RequestTrace } from "@/features/requests/request-trace";

export const metadata: Metadata = { title: "リクエストの記録" };

export default function RequestPage({ searchParams }: PageProps<"/requests">) {
  return (
    <>
      <BackLink href="/search">検索</BackLink>
      <Suspense fallback={<Loading />}>
        <RequestTrace searchParams={searchParams} />
      </Suspense>
    </>
  );
}
