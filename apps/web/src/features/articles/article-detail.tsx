import Link from "next/link";
import { PageHeader } from "@/components/page-header";
import { buttonVariants } from "@/components/ui/button";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { getViewer } from "@/features/shell/viewer";
import { formatDate } from "@/lib/format";
import { ArticleBadges } from "./article-badges";
import { ArticleForm } from "./article-form";
import { loadArticle } from "./load-article";

type Props = { params: Promise<{ id: string }> };

export async function ArticleDetail({ params }: Props) {
  const { id } = await params;
  const [article, viewer] = await Promise.all([loadArticle(id), getViewer()]);

  return (
    <article className="max-w-3xl">
      <PageHeader
        title={article.title}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm">
            <ArticleBadges {...article} />
            {INQUIRY_CATEGORIES[article.category]}
          </span>
        }
      >
        {viewer.canWriteArticles && (
          <Link
            href={`/articles/${article.id}/edit`}
            className={buttonVariants({ variant: "outline" })}
          >
            書き換える
          </Link>
        )}
      </PageHeader>
      <p className="rounded-xl border bg-card p-5 leading-7 break-words whitespace-pre-wrap">
        {article.body}
      </p>
      <p className="mt-4 text-sm leading-6 text-muted-foreground">
        作成：{article.author.name}・{formatDate(article.updatedAt)}に更新
        {article.investigation && (
          <>
            <br />
            もとになった調査：
            <Link
              href={`/investigations/${article.investigation.id}`}
              className="text-primary underline underline-offset-4"
            >
              {article.investigation.title}
            </Link>
          </>
        )}
      </p>
    </article>
  );
}

export async function EditArticle({ params }: Props) {
  const { id } = await params;
  const article = await loadArticle(id);
  return (
    <ArticleForm
      articleId={article.id}
      title={article.title}
      body={article.body}
      category={article.category}
      audience={article.audience}
      published={Boolean(article.publishedAt)}
    />
  );
}
