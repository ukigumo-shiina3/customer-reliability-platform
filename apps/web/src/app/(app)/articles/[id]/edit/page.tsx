import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { EditArticle } from "@/features/articles/article-detail";

export const metadata: Metadata = { title: "記事を書き換える" };

export default function EditArticlePage({
  params,
}: PageProps<"/articles/[id]/edit">) {
  return (
    <>
      <BackLink href="/articles">ナレッジの一覧</BackLink>
      <PageHeader title="記事を書き換える" />
      <Suspense fallback={<Loading />}>
        <EditArticle params={params} />
      </Suspense>
    </>
  );
}
