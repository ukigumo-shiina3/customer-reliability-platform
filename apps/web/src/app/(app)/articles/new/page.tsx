import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { NewArticle } from "@/features/articles/new-article";

export const metadata: Metadata = { title: "記事を書く" };

export default function NewArticlePage({
  searchParams,
}: PageProps<"/articles/new">) {
  return (
    <>
      <BackLink href="/articles">ナレッジの一覧</BackLink>
      <PageHeader title="記事を書く" />
      <Suspense fallback={<Loading />}>
        <NewArticle searchParams={searchParams} />
      </Suspense>
    </>
  );
}
