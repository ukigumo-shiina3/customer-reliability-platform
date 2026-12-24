import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { Search } from "@/features/search/search-results";

export const metadata: Metadata = { title: "検索" };

export default function SearchPage({ searchParams }: PageProps<"/search">) {
  return (
    <>
      <PageHeader
        title="検索"
        description="顧客、問い合わせ、エラーの記録をまとめて探します。"
      />
      <Suspense fallback={<Loading />}>
        <Search searchParams={searchParams} />
      </Suspense>
    </>
  );
}
