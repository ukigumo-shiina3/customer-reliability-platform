import Form from "next/form";
import Link from "next/link";
import { Empty } from "@/components/empty";
import { Pagination } from "@/components/pagination";
import { SelectField } from "@/components/select-field";
import { Button, buttonVariants } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { graphql } from "@/gql";
import type { InquiriesQuery } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";
import {
  hrefWith,
  readOption,
  readPage,
  readText,
  type SearchParams,
} from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { InquiryStatusBadge } from "./inquiry-status";
import { INQUIRY_CATEGORIES, INQUIRY_FILTERS } from "./labels";

const InquiriesQuery = graphql(`
  query Inquiries(
    $search: String
    $status: InquiryFilter
    $category: InquiryCategory
    $mine: Boolean
    $page: Int
  ) {
    inquiries(
      search: $search
      status: $status
      category: $category
      mine: $mine
      page: $page
    ) {
      totalCount
      page
      pageCount
      nodes {
        id
        subject
        category
        status
        receivedAt
        firstRepliedAt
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

const FILTERS = { ALL: "すべて", ...INQUIRY_FILTERS };

export async function InquiryList({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const params = await searchParams;
  const search = readText(params.search);
  const filter = readOption(params.status, FILTERS) ?? "UNFINISHED";
  const category = readOption(params.category, INQUIRY_CATEGORIES);
  const mine = params.mine === "1";
  const { inquiries } = await executeAsViewer(InquiriesQuery, {
    search,
    status: filter === "ALL" ? undefined : filter,
    category,
    mine,
    page: readPage(params.page),
  });

  return (
    <>
      <Form
        action="/inquiries"
        className="mb-4 flex flex-wrap items-end gap-3 text-sm"
      >
        <label className="flex min-w-56 flex-1 flex-col gap-1.5 font-medium">
          件名・企業名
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
          label="状況"
          name="status"
          options={FILTERS}
          defaultValue={filter}
        />
        <SelectField
          label="種類"
          name="category"
          options={INQUIRY_CATEGORIES}
          defaultValue={category}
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
        <Link
          href="/inquiries"
          className={buttonVariants({ variant: "ghost" })}
        >
          条件を消す
        </Link>
      </Form>
      {inquiries.nodes.length > 0 ? (
        <InquiryTable inquiries={inquiries.nodes} />
      ) : (
        <Empty>条件に合う問い合わせはありません。</Empty>
      )}
      <Pagination
        page={inquiries.page}
        pageCount={inquiries.pageCount}
        totalCount={inquiries.totalCount}
        hrefFor={(page) =>
          hrefWith("/inquiries", {
            search,
            status: filter,
            category,
            mine: mine ? "1" : undefined,
            page,
          })
        }
      />
    </>
  );
}

function InquiryTable({
  inquiries,
}: {
  inquiries: InquiriesQuery["inquiries"]["nodes"];
}) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead scope="col">件名</TableHead>
            <TableHead scope="col">状況</TableHead>
            <TableHead scope="col">種類</TableHead>
            <TableHead scope="col">担当</TableHead>
            <TableHead scope="col">受付</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {inquiries.map((inquiry) => (
            <TableRow key={inquiry.id}>
              <th
                scope="row"
                className="min-w-56 p-2 text-left font-normal whitespace-normal"
              >
                <Link
                  href={`/inquiries/${inquiry.id}`}
                  className="font-medium text-primary underline-offset-4 hover:underline"
                >
                  {inquiry.subject}
                </Link>
                <span className="block text-muted-foreground">
                  {inquiry.customer.name}
                </span>
              </th>
              <TableCell>
                <InquiryStatusBadge status={inquiry.status} />
              </TableCell>
              <TableCell>{INQUIRY_CATEGORIES[inquiry.category]}</TableCell>
              <TableCell>
                {inquiry.assignee?.name ?? (
                  <span className="text-muted-foreground">未定</span>
                )}
              </TableCell>
              <TableCell className="tabular-nums">
                {formatDateTime(inquiry.receivedAt)}
                {!inquiry.firstRepliedAt && inquiry.status !== "CLOSED" && (
                  <span className="block text-muted-foreground">
                    まだ回答していません
                  </span>
                )}
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
  );
}
