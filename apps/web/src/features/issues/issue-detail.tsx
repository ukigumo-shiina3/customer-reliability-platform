import Link from "next/link";
import { notFound } from "next/navigation";
import { FactList } from "@/components/fact-list";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import { formatDateTime } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";
import { handleIssue } from "./actions";
import { HandleForm } from "./handle-form";
import { IssueStatusBadge } from "./issue-status";

const IssueQuery = graphql(`
  query Issue($id: ID!) {
    issue(id: $id) {
      id
      title
      condition
      status
      summary
      facts {
        label
        value
      }
      outcome
      detectedAt
      lastFoundAt
      clearedAt
      finishedAt
      customer {
        id
        name
      }
      assignee {
        id
        name
      }
    }
    members {
      id
      name
    }
  }
`);

export async function IssueDetail({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const [{ issue, members }, viewer] = await Promise.all([
    loadIssue(id),
    getViewer(),
  ]);

  return (
    <>
      <PageHeader
        title={issue.title}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1">
            <IssueStatusBadge status={issue.status} />
            <Link
              href={`/customers/${issue.customer.id}`}
              className="text-primary underline-offset-4 hover:underline"
            >
              {issue.customer.name}
            </Link>
          </span>
        }
      />
      {issue.clearedAt && !issue.finishedAt && (
        <p
          role="note"
          className="mb-6 rounded-xl border border-emerald-300 bg-emerald-50 p-4 leading-7"
        >
          {formatDateTime(issue.clearedAt)}
          の確認では、この条件に当てはまらなくなっています。問題がなければ「対応済み」にしてください。
        </p>
      )}
      <div className="grid items-start gap-5 lg:grid-cols-3">
        <div className="flex min-w-0 flex-col gap-5 lg:col-span-2">
          <Section title="支援が必要と判断した理由">
            <p className="text-lg font-medium">{issue.summary}</p>
            <FactList
              className="mt-4 grid gap-4 sm:grid-cols-2"
              facts={issue.facts}
            />
          </Section>
          <Section title="見つける条件">
            <p>{issue.condition}</p>
            <p className="mt-2 text-sm text-muted-foreground">
              条件は
              <Link
                href="/settings/detection"
                className="text-primary underline underline-offset-4"
              >
                課題を見つける条件
              </Link>
              で確認できます。
            </p>
          </Section>
        </div>
        <div className="flex min-w-0 flex-col gap-5">
          <Section title="対応">
            {viewer.canHandleIssues ? (
              <HandleForm
                issueId={issue.id}
                status={issue.status === "CLEARED" ? "OPEN" : issue.status}
                assigneeId={issue.assignee?.id}
                outcome={issue.outcome ?? ""}
                members={Object.fromEntries(
                  members.map((member) => [member.id, member.name]),
                )}
                action={handleIssue}
              />
            ) : (
              <FactList
                facts={[
                  { label: "担当者", value: issue.assignee?.name ?? "未定" },
                  {
                    label: "対応の結果",
                    value: issue.outcome ?? "まだ記録がありません",
                  },
                ]}
              />
            )}
          </Section>
          <Section title="記録">
            <FactList
              facts={[
                { label: "発見", value: formatDateTime(issue.detectedAt) },
                {
                  label: "当てはまることを最後に確認",
                  value: formatDateTime(issue.lastFoundAt),
                },
                ...(issue.finishedAt
                  ? [
                      {
                        label: "対応の終了",
                        value: formatDateTime(issue.finishedAt),
                      },
                    ]
                  : []),
              ]}
            />
          </Section>
        </div>
      </div>
    </>
  );
}

async function loadIssue(id: string) {
  try {
    return await executeAsViewer(IssueQuery, { id });
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
