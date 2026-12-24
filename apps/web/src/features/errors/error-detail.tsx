import Link from "next/link";
import { notFound } from "next/navigation";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { InquiryStatusBadge } from "@/features/inquiries/inquiry-status";
import { RequestLink } from "@/features/requests/request-link";
import { graphql } from "@/gql";
import type { ErrorGroupQuery } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";

const ErrorGroupQuery = graphql(`
  query ErrorGroup($key: String!) {
    errorGroup(key: $key) {
      errorClass
      message
      count
      customerCount
      firstAt
      lastAt
      affected {
        count
        firstAt
        lastAt
        requestId
        customer {
          id
          name
        }
        inquiries {
          id
          subject
          status
        }
      }
    }
    dashboard {
      customersWithoutData
    }
  }
`);

type Affected = ErrorGroupQuery["errorGroup"]["affected"][number];

const LINK =
  "font-medium text-primary underline-offset-4 hover:underline break-words";

export async function ErrorDetail({
  params,
}: {
  params: Promise<{ key: string }>;
}) {
  const { key } = await params;
  const { errorGroup: group, dashboard } = await loadGroup(key);
  const silent = group.affected.filter((row) => row.inquiries.length === 0);

  return (
    <>
      <PageHeader
        title={group.message ?? "詳しい内容が記録されていないエラー"}
        description={
          <>
            {group.errorClass && (
              <span className="block font-mono text-sm break-all">
                {group.errorClass}
              </span>
            )}
            {formatDateTime(group.firstAt)}から{formatDateTime(group.lastAt)}
            までに{group.count}回
          </>
        }
      />
      <Section
        title={`影響を受けた顧客（${group.customerCount}社）`}
        note={
          silent.length > 0
            ? `このうち${silent.length}社からは、発生してから問い合わせが来ていません。`
            : "すべての顧客から、発生した後に問い合わせが来ています。"
        }
      >
        <ul className="divide-y text-sm">
          {group.affected.map((row) => (
            <AffectedCustomer key={row.customer.id} row={row} />
          ))}
        </ul>
      </Section>
      <p className="mt-4 max-w-prose text-sm leading-6 text-muted-foreground">
        直近28日間の、種類と内容が同じエラーです（数字だけの違いは同じとみなします）。
        {dashboard.customersWithoutData > 0 && (
          <>
            利用データが届いていない
            <Link
              href="/customers?data=NOT_CURRENT"
              className="text-primary underline underline-offset-4"
            >
              {dashboard.customersWithoutData}社
            </Link>
            は、影響の有無を確認できません。
          </>
        )}
      </p>
    </>
  );
}

function AffectedCustomer({ row }: { row: Affected }) {
  return (
    <li className="grid gap-x-6 gap-y-2 py-4 first:pt-0 last:pb-0 md:grid-cols-2">
      <div className="min-w-0">
        <Link href={`/customers/${row.customer.id}`} className={LINK}>
          {row.customer.name}
        </Link>
        <p className="mt-1 text-muted-foreground">
          {row.count}回・最後は{formatDateTime(row.lastAt)}
        </p>
        {row.requestId && <RequestLink id={row.requestId} />}
      </div>
      <div className="min-w-0">
        {row.inquiries.length === 0 ? (
          <p className="font-medium text-amber-800">
            発生してから問い合わせなし
          </p>
        ) : (
          <>
            <p className="text-muted-foreground">発生した後の問い合わせ</p>
            <ul className="mt-1 flex flex-col gap-1">
              {row.inquiries.map((inquiry) => (
                <li
                  key={inquiry.id}
                  className="flex flex-wrap items-center gap-2"
                >
                  <Link href={`/inquiries/${inquiry.id}`} className={LINK}>
                    {inquiry.subject}
                  </Link>
                  <InquiryStatusBadge status={inquiry.status} />
                </li>
              ))}
            </ul>
          </>
        )}
      </div>
    </li>
  );
}

async function loadGroup(key: string) {
  try {
    return await executeAsViewer(ErrorGroupQuery, { key });
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
