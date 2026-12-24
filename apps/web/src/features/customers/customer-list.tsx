import Form from "next/form";
import Link from "next/link";
import { Pagination } from "@/components/pagination";
import { Button, buttonVariants } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { SelectField } from "@/components/select-field";
import { Empty } from "@/components/empty";
import { graphql } from "@/gql";
import type { CustomerDataFilter, CustomerSort } from "@/gql/graphql";
import {
  hrefWith,
  readOption,
  readPage,
  readText,
  type SearchParams,
} from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { CustomerTable } from "./customer-table";

const CustomersQuery = graphql(`
  query Customers(
    $search: String
    $dataStatus: CustomerDataFilter
    $needsSupport: Boolean
    $sort: CustomerSort
    $page: Int
  ) {
    customers(
      search: $search
      dataStatus: $dataStatus
      needsSupport: $needsSupport
      sort: $sort
      page: $page
    ) {
      totalCount
      page
      pageCount
      nodes {
        id
        name
        externalId
        planLabel
        dataStatus
        lastLoginOn
        loginCount
        previousLoginCount
        errorCount
        onboardingDone
        onboardingTotal
        issues {
          id
          title
        }
      }
    }
  }
`);

const DATA_FILTERS: Record<CustomerDataFilter, string> = {
  CURRENT: "届いている",
  NOT_CURRENT: "届いていない（判定不能）",
};

const SORTS: Record<CustomerSort, string> = {
  NAME: "名前順",
  LAST_LOGIN: "最後のログインが古い順",
};

export async function CustomerList({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const params = await searchParams;
  const search = readText(params.search);
  const dataStatus = readOption(params.data, DATA_FILTERS);
  const needsSupport = params.support === "1";
  const sort = readOption(params.sort, SORTS);
  const { customers } = await executeAsViewer(CustomersQuery, {
    search,
    dataStatus,
    needsSupport,
    sort,
    page: readPage(params.page),
  });

  return (
    <>
      <Form
        action="/customers"
        className="mb-4 flex flex-wrap items-end gap-3 text-sm"
      >
        <label className="flex min-w-56 flex-1 flex-col gap-1.5 font-medium">
          企業名・顧客番号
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
          label="利用データ"
          name="data"
          options={DATA_FILTERS}
          defaultValue={dataStatus}
          emptyLabel="すべて"
        />
        <SelectField
          label="並び順"
          name="sort"
          options={SORTS}
          defaultValue={sort ?? "NAME"}
        />
        <label className="flex h-9 items-center gap-2 font-medium">
          <input
            key={String(needsSupport)}
            type="checkbox"
            name="support"
            value="1"
            defaultChecked={needsSupport}
            className="size-4 accent-primary"
          />
          支援が必要
        </label>
        <Button type="submit">絞り込む</Button>
        {(search || dataStatus || needsSupport || sort) && (
          <Link
            href="/customers"
            className={buttonVariants({ variant: "ghost" })}
          >
            条件を消す
          </Link>
        )}
      </Form>
      {customers.nodes.length > 0 ? (
        <CustomerTable customers={customers.nodes} />
      ) : (
        <Empty>
          {search || dataStatus || needsSupport
            ? "条件に合う顧客はいません。条件を変えてお試しください。"
            : "顧客はまだ登録されていません。連携しているサービスから情報が届くと、ここに表示します。"}
        </Empty>
      )}
      <Pagination
        page={customers.page}
        pageCount={customers.pageCount}
        totalCount={customers.totalCount}
        hrefFor={(page) =>
          hrefWith("/customers", {
            search,
            data: dataStatus,
            support: needsSupport ? "1" : undefined,
            sort,
            page,
          })
        }
      />
    </>
  );
}
