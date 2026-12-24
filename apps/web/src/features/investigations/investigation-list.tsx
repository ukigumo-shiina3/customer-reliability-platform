import Form from "next/form";
import Link from "next/link";
import { Empty } from "@/components/empty";
import { Pagination } from "@/components/pagination";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { graphql } from "@/gql";
import { formatDateTime } from "@/lib/format";
import {
  hrefWith,
  readOption,
  readPage,
  type SearchParams,
} from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";

const InvestigationsQuery = graphql(`
  query Investigations($concluded: Boolean, $mine: Boolean, $page: Int) {
    investigations(concluded: $concluded, mine: $mine, page: $page) {
      totalCount
      page
      pageCount
      nodes {
        id
        title
        cause
        concludedAt
        updatedAt
        customer {
          name
        }
        assignee {
          name
        }
      }
    }
  }
`);

const FILTERS = { ONGOING: "調査中", CONCLUDED: "終わったもの", ALL: "すべて" };

export async function InvestigationList({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const params = await searchParams;
  const filter = readOption(params.status, FILTERS) ?? "ONGOING";
  const mine = params.mine === "1";
  const { investigations } = await executeAsViewer(InvestigationsQuery, {
    concluded: filter === "ALL" ? undefined : filter === "CONCLUDED",
    mine,
    page: readPage(params.page),
  });

  return (
    <>
      <Form
        action="/investigations"
        className="mb-4 flex flex-wrap items-end gap-3 text-sm"
      >
        <SelectField
          label="状況"
          name="status"
          options={FILTERS}
          defaultValue={filter}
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
      </Form>
      {investigations.nodes.length > 0 ? (
        <ul className="divide-y rounded-xl border bg-card">
          {investigations.nodes.map((investigation) => (
            <li
              key={investigation.id}
              className="grid gap-x-6 gap-y-2 p-4 md:grid-cols-[1fr_auto]"
            >
              <div className="min-w-0">
                <p className="text-sm text-muted-foreground">
                  {investigation.customer.name}
                </p>
                <Link
                  href={`/investigations/${investigation.id}`}
                  className="font-medium break-words text-primary underline-offset-4 hover:underline"
                >
                  {investigation.title}
                </Link>
                {investigation.concludedAt && (
                  <p className="mt-1 leading-6 break-words">
                    原因：{investigation.cause}
                  </p>
                )}
              </div>
              <p className="text-sm text-muted-foreground md:text-right">
                <span className="block">
                  担当：{investigation.assignee?.name ?? "未定"}
                </span>
                {investigation.concludedAt
                  ? `${formatDateTime(investigation.concludedAt)}に終了`
                  : `${formatDateTime(investigation.updatedAt)}に更新`}
              </p>
            </li>
          ))}
        </ul>
      ) : (
        <Empty>
          条件に合う調査はありません。調査は、問い合わせやリクエストの記録から始められます。
        </Empty>
      )}
      <Pagination
        page={investigations.page}
        pageCount={investigations.pageCount}
        totalCount={investigations.totalCount}
        hrefFor={(page) =>
          hrefWith("/investigations", {
            status: filter,
            mine: mine ? "1" : undefined,
            page,
          })
        }
      />
    </>
  );
}
