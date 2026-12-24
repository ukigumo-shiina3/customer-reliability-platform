import Link from "next/link";
import type { ReactNode } from "react";
import { ArticleBadges } from "@/features/articles/article-badges";
import type { InquiryQuery } from "@/gql/graphql";

type Related = InquiryQuery["inquiry"]["related"];

/** What may help with the answer. The person answering judges whether it applies. */
export function RelatedKnowledge({ related }: { related: Related }) {
  const { articles, inquiries, investigations } = related;
  if (articles.length + inquiries.length + investigations.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">
        似た記録は見つかりませんでした。
      </p>
    );
  }
  return (
    <div className="flex flex-col gap-4 text-sm">
      <Group title="ナレッジ" show={articles.length > 0}>
        {articles.map((article) => (
          <Item
            key={article.id}
            href={`/articles/${article.id}`}
            title={article.title}
          >
            <ArticleBadges {...article} />
          </Item>
        ))}
      </Group>
      <Group title="解決した問い合わせ" show={inquiries.length > 0}>
        {inquiries.map((inquiry) => (
          <Item
            key={inquiry.id}
            href={`/inquiries/${inquiry.id}`}
            title={inquiry.subject}
          >
            <span className="text-muted-foreground">
              {inquiry.customer.name}
            </span>
          </Item>
        ))}
      </Group>
      <Group title="終わった調査" show={investigations.length > 0}>
        {investigations.map((investigation) => (
          <Item
            key={investigation.id}
            href={`/investigations/${investigation.id}`}
            title={investigation.title}
          >
            <span className="text-muted-foreground">
              {investigation.customer.name}
            </span>
          </Item>
        ))}
      </Group>
    </div>
  );
}

type GroupProps = { title: string; show: boolean; children: ReactNode };

function Group({ title, show, children }: GroupProps) {
  if (!show) return null;
  return (
    <div>
      <h3 className="text-muted-foreground">{title}</h3>
      <ul className="mt-2 flex flex-col gap-3">{children}</ul>
    </div>
  );
}

type ItemProps = { href: string; title: string; children: ReactNode };

function Item({ href, title, children }: ItemProps) {
  return (
    <li className="flex flex-col items-start gap-1">
      <Link
        href={href}
        className="font-medium break-words text-primary underline-offset-4 hover:underline"
      >
        {title}
      </Link>
      {children}
    </li>
  );
}
