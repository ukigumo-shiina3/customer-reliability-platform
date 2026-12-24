import { FactList } from "@/components/fact-list";
import { RefreshWhileRunning } from "@/components/refresh-while-running";
import type { JobRerunStatus, RequestTraceQuery } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";
import { RequestLink } from "./request-link";
import { RerunForm } from "./rerun-form";

type FailedJobData = NonNullable<
  RequestTraceQuery["requestTrace"]["failedJob"]
>;

const RERUN_STATUSES: Record<JobRerunStatus, string> = {
  REQUESTED: "受け付けました",
  RUNNING: "実行しています",
  SUCCEEDED: "成功しました",
  FAILED: "失敗しました",
  UNKNOWN:
    "結果を確認できませんでした。実行された可能性があるため、サービス側の記録を確かめてください",
};

type Props = { job: FailedJobData; customerName: string; canRerun: boolean };

/** Whether the failed job may be run again, why, and what came of it. */
export function FailedJob({ job, customerName, canRerun }: Props) {
  if (job.rerun) return <Rerun rerun={job.rerun} />;

  const allowed = job.blockers.length === 0;
  return (
    <div className="text-sm leading-6">
      <p className="font-medium">
        {allowed ? "再実行できます。" : "再実行できません。"}
      </p>
      <ul className="mt-2 flex list-disc flex-col gap-1 pl-5">
        {(allowed ? job.reasons : job.blockers).map((text) => (
          <li key={text}>{text}</li>
        ))}
      </ul>
      {allowed &&
        (canRerun ? (
          <RerunForm
            eventId={job.eventId}
            jobLabel={job.jobLabel}
            customerName={customerName}
          />
        ) : (
          <p className="mt-3 text-muted-foreground">
            再実行は、CREか管理者に依頼してください。
          </p>
        ))}
    </div>
  );
}

function Rerun({ rerun }: { rerun: NonNullable<FailedJobData["rerun"]> }) {
  return (
    <>
      {!rerun.finishedAt && <RefreshWhileRunning />}
      <FactList
        facts={[
          { label: "結果", value: RERUN_STATUSES[rerun.status] },
          {
            label: "再実行した人",
            value: `${rerun.requestedByName}（${formatDateTime(rerun.createdAt)}）`,
          },
          { label: "理由", value: rerun.reason },
          ...(rerun.resultRequestId
            ? [
                {
                  label: "再実行の記録",
                  value: <RequestLink id={rerun.resultRequestId} />,
                },
              ]
            : []),
        ]}
      />
    </>
  );
}
