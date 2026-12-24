import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { ArticleList } from "@/features/articles/article-list";

export const metadata: Metadata = { title: "ナレッジ" };

export default function ArticlesPage({ searchParams }: PageProps<"/articles">) {
  return (
    <>
      <PageHeader
        title="ナレッジ"
        description="次に同じことが起きたときに役立つ記事です。"
      />
      <Suspense fallback={<Loading />}>
        <ArticleList searchParams={searchParams} />
      </Suspense>
    </>
  );
}
