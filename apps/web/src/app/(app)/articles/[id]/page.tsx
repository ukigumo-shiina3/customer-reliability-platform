import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { ArticleDetail } from "@/features/articles/article-detail";

export const metadata: Metadata = { title: "ナレッジの記事" };

export default function ArticlePage({ params }: PageProps<"/articles/[id]">) {
  return (
    <>
      <BackLink href="/articles">ナレッジの一覧</BackLink>
      <Suspense fallback={<Loading />}>
        <ArticleDetail params={params} />
      </Suspense>
    </>
  );
}
