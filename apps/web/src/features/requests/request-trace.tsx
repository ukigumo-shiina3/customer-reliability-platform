import { CircleIcon, CircleXIcon } from "lucide-react";
import Link from "next/link";
import { notFound } from "next/navigation";
import { FactList } from "@/components/fact-list";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { StartInvestigation } from "@/features/investigations/start-form";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import type { RequestTraceQuery } from "@/gql/graphql";
import { formatDate, formatDateTime, formatTime } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { readText, type SearchParams } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { FailedJob } from "./failed-job";
import { RequestLink } from "./request-link";

const RequestTraceQuery = graphql(`
  query RequestTrace($id: String!) {
    requestTrace(id: $id) {
      id
      customers {
        id
        name
        settings {
          label
          value
        }
      }
      events {
        id
        occurredAt
        title
        failed
        errorGroupKey
        facts {
          label
          value
        }
      }
      inquiries {
        id
        subject
        receivedAt
      }
      investigations {
        id
        title
        concludedAt
      }
      failedJob {
        eventId
        jobLabel
        blockers
        reasons
        rerun {
          status
          reason
          requestedByName
          createdAt
          finishedAt
          resultRequestId
        }
      }
      jobRuns {
        id
        occurredAt
        jobLabel
        succeeded
        rerun
        message
        requestId
      }
    }
  }
`);

type Trace = RequestTraceQuery["requestTrace"];

export async function RequestTrace({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const id = readText((await searchParams).id, 255);
  const [trace, viewer] = await Promise.all([loadTrace(id), getViewer()]);

  return (
    <>
      <PageHeader
        title="リクエストの記録"
        description={
          <span className="font-mono text-sm break-all">{trace.id}</span>
        }
      />
      <div className="grid items-start gap-5 lg:grid-cols-3">
        <div className="flex min-w-0 flex-col gap-5 lg:col-span-2">
          <Section title="起きたこと" note="古い順">
            {trace.events.length > 0 ? (
              <Timeline events={trace.events} />
            ) : (
              <p className="leading-7 text-muted-foreground">
                このIDの記録は届いていません。IDが正しいか、利用データが届いているかを確認してください。
              </p>
            )}
          </Section>
          {trace.failedJob && (
            <Section title={`「${trace.failedJob.jobLabel}」の再実行`}>
              <FailedJob
                job={trace.failedJob}
                customerName={trace.customers[0].name}
                canRerun={viewer.canRerunJobs}
              />
            </Section>
          )}
          {trace.jobRuns.length > 0 && (
            <Section
              title={`「${trace.jobRuns[0].jobLabel}」の最近の実行`}
              note="同じ顧客の記録です。新しい順に10件まで表示します。"
            >
              <JobRuns runs={trace.jobRuns} currentId={trace.id} />
            </Section>
          )}
        </div>
        <div className="flex min-w-0 flex-col gap-5">
          {trace.customers.map((customer) => (
            <Section key={customer.id} title="顧客">
              <Link
                href={`/customers/${customer.id}`}
                className="font-medium text-primary underline-offset-4 hover:underline"
              >
                {customer.name}
              </Link>
              {customer.settings.length > 0 && (
                <FactList className="mt-4" facts={customer.settings} />
              )}
            </Section>
          ))}
          <Section title="調査">
            <Investigations trace={trace} canStart={viewer.canInvestigate} />
          </Section>
          <Section title="このIDが書かれた問い合わせ">
            {trace.inquiries.length > 0 ? (
              <ul className="flex flex-col gap-3 text-sm">
                {trace.inquiries.map((inquiry) => (
                  <li key={inquiry.id}>
                    <Link
                      href={`/inquiries/${inquiry.id}`}
                      className="font-medium text-primary underline-offset-4 hover:underline"
                    >
                      {inquiry.subject}
                    </Link>
                    <span className="block text-muted-foreground">
                      {formatDate(inquiry.receivedAt)}に受付
                    </span>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="text-sm text-muted-foreground">ありません。</p>
            )}
          </Section>
        </div>
      </div>
    </>
  );
}

function Investigations({
  trace,
  canStart,
}: {
  trace: Trace;
  canStart: boolean;
}) {
  const failure = trace.events.findLast((event) => event.failed);
  if (trace.investigations.length > 0) {
    return (
      <ul className="flex flex-col gap-3 text-sm">
        {trace.investigations.map((investigation) => (
          <li key={investigation.id}>
            <Link
              href={`/investigations/${investigation.id}`}
              className="font-medium text-primary underline-offset-4 hover:underline"
            >
              {investigation.title}
            </Link>
            <span className="block text-muted-foreground">
              {investigation.concludedAt ? "終了" : "調査中"}
            </span>
          </li>
        ))}
      </ul>
    );
  }
  // One that belongs to an inquiry is started there, so that the two stay together.
  if (canStart && failure && trace.inquiries.length === 0) {
    return (
      <StartInvestigation
        customerId={trace.customers[0].id}
        title={failure.title.slice(0, 200)}
        requestId={trace.id}
      />
    );
  }
  return (
    <p className="text-sm text-muted-foreground">
      {trace.inquiries.length > 0
        ? "調査は、下の問い合わせから始められます。"
        : "調査はしていません。"}
    </p>
  );
}

function Timeline({ events }: { events: Trace["events"] }) {
  return (
    <ol className="flex flex-col gap-6">
      {events.map((event) => (
        <li key={event.id} className="flex gap-3">
          {event.failed ? (
            <CircleXIcon
              role="img"
              aria-label="失敗"
              className="mt-0.5 size-5 shrink-0 text-red-700"
            />
          ) : (
            <CircleIcon
              aria-hidden="true"
              className="mt-0.5 size-5 shrink-0 text-muted-foreground"
            />
          )}
          <div className="min-w-0 flex-1">
            <p className="font-medium break-words">{event.title}</p>
            <p className="text-sm text-muted-foreground tabular-nums">
              {formatDate(event.occurredAt)} {formatTime(event.occurredAt)}
            </p>
            {event.facts.length > 0 && (
              <FactList
                className="mt-3 grid gap-3 rounded-lg bg-muted/50 p-3 sm:grid-cols-2"
                facts={event.facts}
              />
            )}
            {event.errorGroupKey && (
              <Link
                href={`/errors/${event.errorGroupKey}`}
                className="mt-2 inline-block text-sm text-primary underline-offset-4 hover:underline"
              >
                同じエラーの影響を受けた顧客
              </Link>
            )}
          </div>
        </li>
      ))}
    </ol>
  );
}

type RunsProps = { runs: Trace["jobRuns"]; currentId: string };

function JobRuns({ runs, currentId }: RunsProps) {
  return (
    <ul className="divide-y text-sm">
      {runs.map((run) => (
        <li key={run.id} className="py-3 first:pt-0 last:pb-0">
          <p className="flex flex-wrap gap-x-3">
            <span className="tabular-nums">
              {formatDateTime(run.occurredAt)}
            </span>
            <span
              className={`font-medium ${run.succeeded ? "text-emerald-700" : "text-red-700"}`}
            >
              {run.rerun && "再実行して"}
              {run.succeeded ? "成功" : "失敗"}
            </span>
          </p>
          {run.message && (
            <p className="mt-0.5 leading-6 break-words">{run.message}</p>
          )}
          {run.requestId === currentId ? (
            <p className="mt-0.5 text-muted-foreground">
              いま表示しているリクエスト
            </p>
          ) : (
            run.requestId && <RequestLink id={run.requestId} />
          )}
        </li>
      ))}
    </ul>
  );
}

async function loadTrace(id: string) {
  if (!id) notFound();
  try {
    return (await executeAsViewer(RequestTraceQuery, { id })).requestTrace;
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
