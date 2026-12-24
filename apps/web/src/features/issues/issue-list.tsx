import Form from "next/form";
import Link from "next/link";
import { Empty } from "@/components/empty";
import { Pagination } from "@/components/pagination";
import { SelectField } from "@/components/select-field";
import { Button, buttonVariants } from "@/components/ui/button";
import { graphql } from "@/gql";
import type { IssuesQuery } from "@/gql/graphql";
import { formatDate, formatDateTime } from "@/lib/format";
import {
  hrefWith,
  readOption,
  readPage,
  type SearchParams,
} from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { IssueStatusBadge } from "./issue-status";
import { ISSUE_FILTERS, ISSUE_KINDS } from "./labels";

const IssuesQuery = graphql(`
  query Issues(
    $status: IssueFilter
    $kind: IssueKind
    $mine: Boolean
    $page: Int
  ) {
    issues(status: $status, kind: $kind, mine: $mine, page: $page) {
      totalCount
      page
      pageCount
      nodes {
        id
        title
        summary
        status
        detectedAt
        clearedAt
        customer {
          name
        }
        assignee {
          name
        }
      }
    }
    detection {
      checkedAt
    }
  }
`);

const FILTERS = { ALL: "すべて", ...ISSUE_FILTERS };

export async function IssueList({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const params = await searchParams;
  const filter = readOption(params.status, FILTERS) ?? "UNFINISHED";
  const kind = readOption(params.kind, ISSUE_KINDS);
  const mine = params.mine === "1";
  const { issues, detection } = await executeAsViewer(IssuesQuery, {
    status: filter === "ALL" ? undefined : filter,
    kind,
    mine,
    page: readPage(params.page),
  });

  return (
    <>
      <Form
        action="/issues"
        className="mb-4 flex flex-wrap items-end gap-3 text-sm"
      >
        <SelectField
          label="状況"
          name="status"
          options={FILTERS}
          defaultValue={filter}
        />
        <SelectField
          label="課題"
          name="kind"
          options={ISSUE_KINDS}
          defaultValue={kind}
          emptyLabel="すべて"
        />
        <label className="flex h-9 items-center gap-2 font-medium">
          <input
            key={String(mine)}
            type="checkbox"
            name="mine"
            value="1"
            defaultChecked={mine}
            className="size-4 accent-primary"
          />
          自分の担当
        </label>
        <Button type="submit">絞り込む</Button>
        <Link href="/issues" className={buttonVariants({ variant: "ghost" })}>
          条件を消す
        </Link>
      </Form>
      {issues.nodes.length > 0 ? (
        <Issues issues={issues.nodes} />
      ) : (
        <Empty>
          {detection.checkedAt
            ? "条件に合う課題はありません。"
            : "顧客の状態をまだ確認していません。しばらくしてから開き直してください。"}
        </Empty>
      )}
      <Pagination
        page={issues.page}
        pageCount={issues.pageCount}
        totalCount={issues.totalCount}
        hrefFor={(page) =>
          hrefWith("/issues", {
            status: filter,
            kind,
            mine: mine ? "1" : undefined,
            page,
          })
        }
      />
      {detection.checkedAt && (
        <p className="mt-2 text-sm text-muted-foreground">
          最後に確認した日時：{formatDateTime(detection.checkedAt)}
        </p>
      )}
    </>
  );
}

function Issues({ issues }: { issues: IssuesQuery["issues"]["nodes"] }) {
  return (
    <ul className="divide-y rounded-xl border bg-card">
      {issues.map((issue) => (
        <li
          key={issue.id}
          className="grid gap-x-6 gap-y-2 p-4 md:grid-cols-[1fr_auto]"
        >
          <div className="min-w-0">
            <p className="text-sm text-muted-foreground">
              {issue.customer.name}
            </p>
            <Link
              href={`/issues/${issue.id}`}
              className="font-medium text-primary underline-offset-4 hover:underline"
            >
              {issue.title}
            </Link>
            <p className="mt-1 leading-6">{issue.summary}</p>
          </div>
          <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm md:flex-col md:items-end">
            <IssueStatusBadge status={issue.status} />
            <span className="text-muted-foreground">
              担当：{issue.assignee?.name ?? "未定"}
            </span>
            <span className="text-muted-foreground">
              {formatDate(issue.detectedAt)}に発見
            </span>
          </div>
        </li>
      ))}
    </ul>
  );
}
