import { CircleCheckIcon, CircleIcon } from "lucide-react";
import Link from "next/link";
import { notFound } from "next/navigation";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { buttonVariants } from "@/components/ui/button";
import { InquiryStatusBadge } from "@/features/inquiries/inquiry-status";
import { CheckList } from "@/features/issues/check-list";
import { IssueStatusBadge } from "@/features/issues/issue-status";
import { RequestLink } from "@/features/requests/request-link";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import type { CustomerQuery } from "@/gql/graphql";
import { formatDate, formatDateTime } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";
import { DataStatusBadge, StaleDataNotice } from "./data-status";
import { UsageChart } from "./usage-chart";

const CustomerQuery = graphql(`
  query Customer($id: ID!) {
    customer(id: $id) {
      id
      name
      externalId
      planLabel
      contractStartedOn
      dataStatus
      lastReceivedAt
      checks {
        kind
        title
        state
        summary
      }
      openIssues {
        id
        title
        status
        summary
        assignee {
          name
        }
      }
      settings {
        label
        value
      }
      onboardingSteps {
        key
        label
        completedAt
      }
      featureUsages {
        key
        label
        lastUsedOn
        daysUsed
      }
      usageDays {
        date
        coverage
        loginCount
        activeUserCount
      }
      recentInquiries {
        id
        subject
        status
        receivedAt
      }
      recentTroubles {
        id
        occurredAt
        jobLabel
        errorClass
        message
        requestId
      }
    }
  }
`);

type Customer = CustomerQuery["customer"];

export async function CustomerDetail({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const [customer, viewer] = await Promise.all([loadCustomer(id), getViewer()]);

  return (
    <>
      <PageHeader
        title={customer.name}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1">
            顧客番号 {customer.externalId}
            <DataStatusBadge status={customer.dataStatus} />
          </span>
        }
      >
        {viewer.canHandleInquiries && (
          <Link
            href={`/inquiries/new?customer=${customer.id}`}
            className={buttonVariants({ variant: "outline" })}
          >
            問い合わせを登録
          </Link>
        )}
      </PageHeader>
      <StaleDataNotice
        status={customer.dataStatus}
        lastReceivedAt={customer.lastReceivedAt}
      />
      <div className="grid gap-5 lg:grid-cols-3">
        {customer.openIssues.length > 0 && (
          <Section title="対応が必要な課題" className="lg:col-span-3">
            <OpenIssues issues={customer.openIssues} />
          </Section>
        )}
        <Section
          title="状態の確認"
          note="いまのデータで判定した結果と、その理由です。"
          className="lg:col-span-3"
        >
          <CheckList checks={customer.checks} />
        </Section>
        <Section
          title="ログインの推移"
          note="直近28日間"
          className="lg:col-span-2"
        >
          <UsageChart days={customer.usageDays} />
        </Section>
        <Section title="契約と設定">
          <Facts customer={customer} />
        </Section>
        <Section title="初期設定の進み具合">
          <OnboardingSteps steps={customer.onboardingSteps} />
        </Section>
        <Section
          title="機能の利用"
          note="契約に含まれる機能（直近28日間）"
          className="lg:col-span-2"
        >
          <FeatureUsages usages={customer.featureUsages} />
        </Section>
        <Section title="最近の問い合わせ" className="lg:col-span-3">
          <Inquiries inquiries={customer.recentInquiries} />
        </Section>
        <Section title="最近のエラーと失敗した処理" className="lg:col-span-3">
          <Troubles troubles={customer.recentTroubles} />
        </Section>
      </div>
    </>
  );
}

async function loadCustomer(id: string) {
  try {
    return (await executeAsViewer(CustomerQuery, { id })).customer;
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}

function Facts({ customer }: { customer: Customer }) {
  const facts = [
    { label: "プラン", value: customer.planLabel ?? "未登録" },
    {
      label: "契約開始日",
      value: customer.contractStartedOn
        ? formatDate(customer.contractStartedOn)
        : "未登録",
    },
    {
      label: "最後にデータを受信した日時",
      value: customer.lastReceivedAt
        ? formatDateTime(customer.lastReceivedAt)
        : "なし",
    },
    ...customer.settings,
  ];
  return (
    <dl className="flex flex-col gap-3 text-sm">
      {facts.map(({ label, value }) => (
        <div key={label}>
          <dt className="text-muted-foreground">{label}</dt>
          <dd className="font-medium break-words">{value}</dd>
        </div>
      ))}
    </dl>
  );
}

function OnboardingSteps({ steps }: { steps: Customer["onboardingSteps"] }) {
  const done = steps.filter((step) => step.completedAt).length;
  return (
    <>
      <p className="mb-3 text-sm">
        {steps.length}項目のうち{done}項目が完了
      </p>
      <ol className="flex flex-col gap-3 text-sm">
        {steps.map((step) => (
          <li key={step.key} className="flex gap-2">
            {step.completedAt ? (
              <CircleCheckIcon
                aria-hidden="true"
                className="mt-0.5 size-4 shrink-0 text-emerald-700"
              />
            ) : (
              <CircleIcon
                aria-hidden="true"
                className="mt-0.5 size-4 shrink-0 text-muted-foreground"
              />
            )}
            <span>
              {step.label}
              <span className="block text-muted-foreground">
                {step.completedAt
                  ? `${formatDate(step.completedAt)}に完了`
                  : "完了の記録なし"}
              </span>
            </span>
          </li>
        ))}
      </ol>
    </>
  );
}

function FeatureUsages({ usages }: { usages: Customer["featureUsages"] }) {
  if (usages.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">
        契約している機能の情報がありません。
      </p>
    );
  }
  return (
    <ul className="divide-y text-sm">
      {usages.map((usage) => (
        <li
          key={usage.key}
          className="flex flex-wrap justify-between gap-x-4 py-2"
        >
          <span className="font-medium">{usage.label}</span>
          <span className="text-muted-foreground">
            {usage.lastUsedOn
              ? `${usage.daysUsed}日利用・最後は${formatDate(usage.lastUsedOn)}`
              : "利用の記録なし"}
          </span>
        </li>
      ))}
    </ul>
  );
}

function OpenIssues({ issues }: { issues: Customer["openIssues"] }) {
  return (
    <ul className="divide-y text-sm">
      {issues.map((issue) => (
        <li
          key={issue.id}
          className="flex flex-wrap items-center gap-x-4 gap-y-1 py-2"
        >
          <IssueStatusBadge status={issue.status} />
          <Link
            href={`/issues/${issue.id}`}
            className="font-medium text-primary underline-offset-4 hover:underline"
          >
            {issue.title}
          </Link>
          <span>{issue.summary}</span>
          <span className="text-muted-foreground">
            担当：{issue.assignee?.name ?? "未定"}
          </span>
        </li>
      ))}
    </ul>
  );
}

function Inquiries({ inquiries }: { inquiries: Customer["recentInquiries"] }) {
  if (inquiries.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">問い合わせはありません。</p>
    );
  }
  return (
    <ul className="divide-y text-sm">
      {inquiries.map((inquiry) => (
        <li
          key={inquiry.id}
          className="flex flex-wrap items-center gap-x-4 gap-y-1 py-2"
        >
          <span className="text-muted-foreground tabular-nums">
            {formatDate(inquiry.receivedAt)}
          </span>
          <Link
            href={`/inquiries/${inquiry.id}`}
            className="font-medium text-primary underline-offset-4 hover:underline"
          >
            {inquiry.subject}
          </Link>
          <InquiryStatusBadge status={inquiry.status} />
        </li>
      ))}
    </ul>
  );
}

function Troubles({ troubles }: { troubles: Customer["recentTroubles"] }) {
  if (troubles.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">
        記録されているエラーはありません。
      </p>
    );
  }
  return (
    <ul className="divide-y text-sm">
      {troubles.map((trouble) => (
        <li key={trouble.id} className="py-3">
          <p className="text-muted-foreground">
            {formatDateTime(trouble.occurredAt)}・
            {trouble.jobLabel ? `${trouble.jobLabel}が失敗` : "エラー"}
          </p>
          <p className="mt-0.5 font-medium break-words">
            {trouble.message ?? "詳しい内容は記録されていません"}
          </p>
          <p className="mt-0.5 flex flex-wrap gap-x-3 font-mono text-xs break-all text-muted-foreground">
            {trouble.errorClass}
            {trouble.requestId && <RequestLink id={trouble.requestId} />}
          </p>
        </li>
      ))}
    </ul>
  );
}
