import Form from "next/form";
import Link from "next/link";
import type { ReactNode } from "react";
import { Empty } from "@/components/empty";
import { Section } from "@/components/section";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { InquiryStatusBadge } from "@/features/inquiries/inquiry-status";
import { RequestLink } from "@/features/requests/request-link";
import { graphql } from "@/gql";
import type { SearchQuery } from "@/gql/graphql";
import { formatDate, formatDateTime } from "@/lib/format";
import { readText, type SearchParams } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";

const SearchQuery = graphql(`
  query Search($term: String!) {
    search(term: $term) {
      requestId
      customers {
        totalCount
        nodes {
          id
          name
          externalId
        }
      }
      inquiries {
        totalCount
        nodes {
          id
          subject
          status
          receivedAt
          customer {
            name
          }
        }
      }
      troubles {
        totalCount
        nodes {
          id
          occurredAt
          jobLabel
          errorClass
          message
          requestId
          customer {
            id
            name
          }
        }
      }
    }
  }
`);

const LINK =
  "font-medium text-primary underline-offset-4 hover:underline break-words";

export async function Search({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const term = readText((await searchParams).q, 255);

  return (
    <>
      <Form action="/search" className="mb-6 flex max-w-2xl gap-3">
        <Input
          key={term}
          type="search"
          name="q"
          aria-label="探す言葉"
          placeholder="企業名、リクエストID、エラーの文など"
          defaultValue={term}
          maxLength={255}
          required
          className="bg-card"
        />
        <Button type="submit">検索</Button>
      </Form>
      {term && <Results term={term} />}
    </>
  );
}

async function Results({ term }: { term: string }) {
  const { search } = await executeAsViewer(SearchQuery, { term });
  const { customers, inquiries, troubles, requestId } = search;
  const total =
    customers.totalCount + inquiries.totalCount + troubles.totalCount;

  if (total === 0 && !requestId) {
    return (
      <Empty>
        「{term}
        」を含む記録はありません。言葉を短くすると見つかることがあります。
      </Empty>
    );
  }
  return (
    <div className="flex flex-col gap-5">
      {requestId && (
        <Section title="リクエストの記録">
          <RequestLink id={requestId} />
          <p className="mt-1 text-sm text-muted-foreground">
            このリクエストで起きたことを、時刻順に見られます。
          </p>
        </Section>
      )}
      <Matches title="顧客" matches={customers}>
        {customers.nodes.map((customer) => (
          <li key={customer.id} className="py-2">
            <Link href={`/customers/${customer.id}`} className={LINK}>
              {customer.name}
            </Link>
            <span className="ml-3 text-muted-foreground">
              {customer.externalId}
            </span>
          </li>
        ))}
      </Matches>
      <Matches title="問い合わせ" matches={inquiries}>
        {inquiries.nodes.map((inquiry) => (
          <li
            key={inquiry.id}
            className="flex flex-wrap items-center gap-x-3 gap-y-1 py-2"
          >
            <Link href={`/inquiries/${inquiry.id}`} className={LINK}>
              {inquiry.subject}
            </Link>
            <InquiryStatusBadge status={inquiry.status} />
            <span className="text-muted-foreground">
              {inquiry.customer.name}・{formatDate(inquiry.receivedAt)}
            </span>
          </li>
        ))}
      </Matches>
      <Matches title="エラーと失敗した処理" matches={troubles}>
        {troubles.nodes.map((trouble) => (
          <Trouble key={trouble.id} trouble={trouble} />
        ))}
      </Matches>
    </div>
  );
}

type MatchesProps = {
  title: string;
  matches: { totalCount: number; nodes: unknown[] };
  children: ReactNode;
};

function Matches({ title, matches, children }: MatchesProps) {
  if (matches.totalCount === 0) return null;
  const shown = matches.nodes.length;
  return (
    <Section
      title={`${title}（${matches.totalCount}件）`}
      note={
        shown < matches.totalCount
          ? `先頭の${shown}件を表示しています。言葉を足すと絞り込めます。`
          : undefined
      }
    >
      <ul className="divide-y text-sm">{children}</ul>
    </Section>
  );
}

function Trouble({
  trouble,
}: {
  trouble: SearchQuery["search"]["troubles"]["nodes"][number];
}) {
  return (
    <li className="py-3">
      <p className="text-muted-foreground">
        <Link href={`/customers/${trouble.customer.id}`} className={LINK}>
          {trouble.customer.name}
        </Link>
        <span className="ml-3">
          {formatDateTime(trouble.occurredAt)}・
          {trouble.jobLabel ? `${trouble.jobLabel}が失敗` : "エラー"}
        </span>
      </p>
      <p className="mt-0.5 break-words">
        {trouble.message ?? "詳しい内容は記録されていません"}
      </p>
      <p className="mt-0.5 flex flex-wrap gap-x-3 font-mono text-xs text-muted-foreground">
        {trouble.errorClass}
        {trouble.requestId && <RequestLink id={trouble.requestId} />}
      </p>
    </li>
  );
}
