import Link from "next/link";
import { RefreshWhileRunning } from "@/components/refresh-while-running";
import { Section } from "@/components/section";
import { CAUSES } from "@/features/improvements/labels";
import type { InquiryQuery } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";
import { ACTIONS } from "./labels";
import { RateForm } from "./rate-form";
import { sourceHref } from "./source-href";
import { StartAgentRun } from "./start-form";

type Run = NonNullable<InquiryQuery["inquiry"]["latestAgentRun"]>;

type Props = {
  inquiryId: string;
  run?: Run | null;
  canStart: boolean;
  canRate: boolean;
};

/** What the agent found and proposes. Nothing is sent until a person does so. */
export function AgentProposal({ inquiryId, run, canStart, canRate }: Props) {
  const running = run?.status === "RUNNING";
  return (
    <Section
      title="AIの調査"
      note="相手には何も送りません。内容を確かめてから使ってください。"
    >
      <div className="flex flex-col gap-4 text-sm leading-6">
        {running && (
          <p role="status">
            調べています…
            <RefreshWhileRunning />
          </p>
        )}
        {run && !running && <Finding run={run} />}
        {run && !running && run.helpful != null && (
          <p>
            担当者の評価：
            {run.unhelpfulCause
              ? `役立たなかった（${CAUSES[run.unhelpfulCause]}）`
              : "役立った"}
          </p>
        )}
        {run && !running && run.helpful == null && canRate && (
          <RateForm key={run.id} runId={run.id} />
        )}
        {canStart && !running && (
          <StartAgentRun inquiryId={inquiryId} again={Boolean(run)} />
        )}
        {!canStart && !run && (
          <p className="text-muted-foreground">まだ調べていません。</p>
        )}
      </div>
    </Section>
  );
}

function Finding({ run }: { run: Run }) {
  return (
    <>
      <div>
        {run.action && <p className="font-medium">{ACTIONS[run.action]}</p>}
        {run.problem && <p className="text-red-700">{run.problem}</p>}
        <p className="text-muted-foreground">
          {formatDateTime(run.createdAt)}
          {run.mock &&
            "・これはモックの結果です。AIは使わず、見つけた記録を決まった形に並べています。"}
        </p>
      </div>
      <Lines title="わかったこと" lines={run.facts} />
      <Lines title="推測（確かめていないこと）" lines={run.guesses} />
      <Lines title="まだわからないこと" lines={run.missing} />
      <Lines title="次にすること" lines={run.nextSteps} />
      {run.sources.length > 0 && (
        <div>
          <h3 className="text-muted-foreground">根拠にした記録</h3>
          <ul className="mt-1 list-disc pl-5">
            {run.sources.map(({ key, title }) => (
              <li key={key}>
                <Link
                  href={sourceHref(key)}
                  className="break-words text-primary underline-offset-4 hover:underline"
                >
                  {title}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      )}
    </>
  );
}

function Lines({ title, lines }: { title: string; lines: string[] }) {
  if (lines.length === 0) return null;
  return (
    <div>
      <h3 className="text-muted-foreground">{title}</h3>
      <ul className="mt-1 list-disc pl-5">
        {lines.map((line) => (
          <li key={line} className="break-words">
            {line}
          </li>
        ))}
      </ul>
    </div>
  );
}
