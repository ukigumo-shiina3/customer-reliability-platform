import Form from "next/form";
import Link from "next/link";
import { Empty } from "@/components/empty";
import { Pagination } from "@/components/pagination";
import { SelectField } from "@/components/select-field";
import { Button, buttonVariants } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import { formatDate } from "@/lib/format";
import {
  hrefWith,
  readOption,
  readPage,
  readText,
  type SearchParams,
} from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { ArticleBadges } from "./article-badges";

const ArticlesQuery = graphql(`
  query Articles($search: String, $category: InquiryCategory, $page: Int) {
    articles(search: $search, category: $category, page: $page) {
      totalCount
      page
      pageCount
      nodes {
        id
        title
        category
        audience
        publishedAt
        updatedAt
      }
    }
  }
`);

export async function ArticleList({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const params = await searchParams;
  const search = readText(params.search);
  const category = readOption(params.category, INQUIRY_CATEGORIES);
  const [{ articles }, viewer] = await Promise.all([
    executeAsViewer(ArticlesQuery, {
      search,
      category,
      page: readPage(params.page),
    }),
    getViewer(),
  ]);

  return (
    <>
      <Form
        action="/articles"
        className="mb-4 flex flex-wrap items-end gap-3 text-sm"
      >
        <label className="flex min-w-56 flex-1 flex-col gap-1.5 font-medium">
          題名・本文
          <Input
            key={search}
            type="search"
            name="search"
            defaultValue={search}
            maxLength={100}
            className="bg-card"
          />
        </label>
        <SelectField
          label="種類"
          name="category"
          options={INQUIRY_CATEGORIES}
          defaultValue={category}
          emptyLabel="すべて"
        />
        <Button type="submit">絞り込む</Button>
        {viewer.canWriteArticles && (
          <Link
            href="/articles/new"
            className={buttonVariants({ variant: "outline" })}
          >
            記事を書く
          </Link>
        )}
      </Form>
      {articles.nodes.length > 0 ? (
        <ul className="divide-y rounded-xl border bg-card">
          {articles.nodes.map((article) => (
            <li
              key={article.id}
              className="flex flex-wrap items-center gap-x-3 gap-y-2 p-4 text-sm"
            >
              <Link
                href={`/articles/${article.id}`}
                className="w-full text-base font-medium break-words text-primary underline-offset-4 hover:underline"
              >
                {article.title}
              </Link>
              <ArticleBadges {...article} />
              <span className="text-muted-foreground">
                {INQUIRY_CATEGORIES[article.category]}・
                {formatDate(article.updatedAt)}に更新
              </span>
            </li>
          ))}
        </ul>
      ) : (
        <Empty>条件に合う記事はありません。</Empty>
      )}
      <Pagination
        page={articles.page}
        pageCount={articles.pageCount}
        totalCount={articles.totalCount}
        hrefFor={(page) => hrefWith("/articles", { search, category, page })}
      />
    </>
  );
}
