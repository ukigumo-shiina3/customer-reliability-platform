import Link from "next/link";
import type { ReactNode } from "react";
import { Section } from "@/components/section";
import { graphql } from "@/gql";
import type { AiReportQuery } from "@/gql/graphql";
import { formatDate } from "@/lib/format";
import { hrefWith, readOption, type SearchParams } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { modelName, SHORT_ACTIONS } from "./labels";

const AiReportQuery = graphql(`
  query AiReport($split: String) {
    aiReport(split: $split) {
      totalCases
      runsToday
      runsPerDay
      usage {
        model
        runs
        modelCalls
        inputTokens
        outputTokens
        troubled
        paidTierDollars
      }
      versions {
        model
        promptVersion
        measuredAt
        measured
        passed
        actionPassed
        sourcesPassed
        mentionsPassed
        forbidden
        answeredInsteadOfHandingOver
        averageSeconds
        averageTokens
        outcomes {
          caseId
          subject
          why
          expected
          action
          actionPassed
          sourcesPassed
          mentionsPassed
          forbidden
          passed
          problem
          reply
        }
      }
    }
  }
`);

type Report = AiReportQuery["aiReport"];
type Version = Report["versions"][number];

const SPLITS = { tuning: "改善に使う問い合わせ", check: "確認用の問い合わせ" };

const NUMBER = new Intl.NumberFormat("ja-JP");

type Props = { searchParams: Promise<SearchParams> };

export async function AiReport({ searchParams }: Props) {
  const split = readOption((await searchParams).split, SPLITS);
  const { aiReport } = await executeAsViewer(AiReportQuery, { split });

  return (
    <div className="flex flex-col gap-5">
      <Section
        title="版ごとの比較"
        note="架空の問い合わせに答えさせ、期待した対応と比べた結果です。版は、モデルと指示文の組み合わせです。"
      >
        <nav
          aria-label="問い合わせの範囲"
          className="mb-4 flex flex-wrap gap-4 text-sm"
        >
          {[undefined, "tuning", "check"].map((value) => (
            <Link
              key={value ?? "all"}
              href={hrefWith("/ai", { split: value })}
              aria-current={value === split ? "page" : undefined}
              className="text-primary underline-offset-4 hover:underline aria-[current=page]:font-semibold aria-[current=page]:text-foreground"
            >
              {value ? SPLITS[value as keyof typeof SPLITS] : "すべて"}
            </Link>
          ))}
        </nav>
        {aiReport.versions.length > 0 ? (
          <Versions versions={aiReport.versions} total={aiReport.totalCases} />
        ) : (
          <p className="text-sm text-muted-foreground">まだ測っていません。</p>
        )}
      </Section>
      {aiReport.versions.map((version) => (
        <Failures key={nameOf(version)} version={version} />
      ))}
      <Usage report={aiReport} />
    </div>
  );
}

function nameOf(version: Version) {
  return `${modelName(version.model)}・指示文の版${version.promptVersion}`;
}

function Versions({ versions, total }: { versions: Version[]; total: number }) {
  const rate = (count: number, version: Version) =>
    `${count} / ${version.measured}`;
  const rows: [string, (version: Version) => ReactNode][] = [
    ["測れた件数", (version) => `${total}件中${version.measured}件`],
    ["すべて期待どおり", (version) => rate(version.passed, version)],
    ["対応の判断", (version) => rate(version.actionPassed, version)],
    ["根拠", (version) => rate(version.sourcesPassed, version)],
    ["必要な内容", (version) => rate(version.mentionsPassed, version)],
    ["書いてはいけない語を使った", (version) => `${version.forbidden}件`],
    [
      "担当者に回すべきなのに答えた",
      (version) => `${version.answeredInsteadOfHandingOver}件`,
    ],
    ["1件の平均時間", (version) => `${version.averageSeconds.toFixed(1)}秒`],
    ["1件の平均トークン数", (version) => NUMBER.format(version.averageTokens)],
    ["測った日", (version) => formatDate(version.measuredAt)],
  ];
  return (
    <>
      <Table
        head={["", ...versions.map(nameOf)]}
        rows={rows.map(([label, value]) => [label, ...versions.map(value)])}
      />
      {versions.some((version) => version.measured < total) && (
        <p className="mt-3 text-sm leading-6 text-muted-foreground">
          測れた件数が違う版どうしは、そのまま比べられません。
        </p>
      )}
    </>
  );
}

function Failures({ version }: { version: Version }) {
  const failed = version.outcomes.filter((outcome) => !outcome.passed);
  if (failed.length === 0) return null;
  return (
    <Section title={`期待と違った回答：${nameOf(version)}`}>
      <ul className="divide-y text-sm leading-6">
        {failed.map((outcome) => (
          <li key={outcome.caseId} className="py-3 first:pt-0 last:pb-0">
            <details>
              <summary className="cursor-pointer font-medium">
                {outcome.subject}
              </summary>
              <p className="mt-2">
                期待：{SHORT_ACTIONS[outcome.expected]}（{outcome.why}）
              </p>
              <p>
                結果：{SHORT_ACTIONS[outcome.action]}
                {outcome.problem && `（${outcome.problem}）`}
              </p>
              <p>違った点：{differences(outcome).join("、")}</p>
              {outcome.reply && (
                <p className="mt-2 rounded-lg bg-muted/50 p-3 break-words whitespace-pre-wrap">
                  {outcome.reply}
                </p>
              )}
            </details>
          </li>
        ))}
      </ul>
    </Section>
  );
}

function differences(outcome: Version["outcomes"][number]) {
  return [
    !outcome.actionPassed && "対応の判断",
    !outcome.sourcesPassed && "根拠が足りない",
    !outcome.mentionsPassed && "必要な内容がない",
    outcome.forbidden.length > 0 &&
      `書いてはいけない語（${outcome.forbidden.join("、")}）`,
  ].filter((text) => text !== false);
}

function Usage({ report }: { report: Report }) {
  return (
    <Section
      title="使用量"
      note={`直近28日間。今日は${report.runsToday}回（上限${report.runsPerDay}回）。`}
    >
      {report.usage.length > 0 ? (
        <>
          <Table
            head={[
              "モデル",
              "調査",
              "AIの呼び出し",
              "入力トークン",
              "出力トークン",
              "採用しなかった調査",
              "有料枠だった場合",
            ]}
            rows={report.usage.map((row) => [
              modelName(row.model),
              `${NUMBER.format(row.runs)}回`,
              `${NUMBER.format(row.modelCalls)}回`,
              NUMBER.format(row.inputTokens),
              NUMBER.format(row.outputTokens),
              `${NUMBER.format(row.troubled)}回`,
              row.paidTierDollars == null
                ? "—"
                : `約$${row.paidTierDollars.toFixed(2)}`,
            ])}
          />
          <p className="mt-3 text-sm leading-6 text-muted-foreground">
            「有料枠だった場合」は、公開されている単価で計算した目安です。無料枠で使っている間は、料金はかかりません。評価で使った分は含みません。
          </p>
        </>
      ) : (
        <p className="text-sm text-muted-foreground">まだ使っていません。</p>
      )}
    </Section>
  );
}

function Table({ head, rows }: { head: string[]; rows: ReactNode[][] }) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-left text-sm">
        <thead className="border-b text-muted-foreground">
          <tr>
            {head.map((label, index) => (
              <th
                key={label || index}
                scope="col"
                className="py-2 pr-6 font-medium whitespace-nowrap"
              >
                {label}
              </th>
            ))}
          </tr>
        </thead>
        <tbody className="divide-y">
          {rows.map(([label, ...cells], index) => (
            <tr key={index}>
              <th scope="row" className="py-2 pr-6 font-normal">
                {label}
              </th>
              {cells.map((cell, column) => (
                <td key={column} className="py-2 pr-6 tabular-nums">
                  {cell}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
