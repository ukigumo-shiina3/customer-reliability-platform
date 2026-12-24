import Link from "next/link";
import { EraseForm } from "@/components/erase-form";
import type { FormAction } from "@/lib/use-action-form";
import { notFound } from "next/navigation";
import { FactList } from "@/components/fact-list";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { Badge } from "@/components/ui/badge";
import { buttonVariants } from "@/components/ui/button";
import { RequestLink } from "@/features/requests/request-link";
import { getViewer } from "@/features/shell/viewer";
import { eraseEntry } from "./actions";
import { graphql } from "@/gql";
import type { InvestigationQuery, MemberRole } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";
import { ConcludeForm, HandOverForm, RecordForm, ReopenForm } from "./forms";
import { ENTRY_KINDS } from "./labels";

const InvestigationQuery = graphql(`
  query Investigation($id: ID!) {
    investigation(id: $id) {
      id
      title
      requestId
      cause
      remedy
      prevention
      concludedAt
      createdAt
      customer {
        id
        name
      }
      inquiry {
        id
        subject
      }
      assignee {
        id
        name
      }
      articles {
        id
        title
      }
      entries {
        id
        kind
        body
        authorName
        handedToName
        createdAt
      }
    }
    members {
      id
      name
      role
    }
  }
`);

type Investigation = InvestigationQuery["investigation"];

const LINK = "text-primary underline-offset-4 hover:underline break-words";
const CANNOT_INVESTIGATE: MemberRole[] = ["VIEWER"];

export async function InvestigationDetail({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const [{ investigation, members }, viewer] = await Promise.all([
    loadInvestigation(id),
    getViewer(),
  ]);
  const ongoing = !investigation.concludedAt;
  // Empties the forms once what they hold is in the record.
  const version = investigation.entries.length;
  const receivers = members.filter(
    (member) =>
      member.id !== investigation.assignee?.id &&
      !CANNOT_INVESTIGATE.includes(member.role),
  );

  return (
    <>
      <PageHeader
        title={investigation.title}
        description={
          <>
            {ongoing ? "調査中" : "調査終了"}・担当：
            {investigation.assignee?.name ?? "未定"}
          </>
        }
      />
      <div className="grid items-start gap-5 lg:grid-cols-3">
        <div className="flex min-w-0 flex-col gap-5 lg:col-span-2">
          {!ongoing && (
            <Conclusion
              investigation={investigation}
              canWrite={viewer.canWriteArticles}
            />
          )}
          <Section title="調査の記録" note="古い順。後から書き換えられません。">
            {investigation.entries.length > 0 ? (
              <Entries
                entries={investigation.entries}
                erase={viewer.canEraseRecords ? eraseEntry : undefined}
              />
            ) : (
              <p className="text-muted-foreground">まだ記録がありません。</p>
            )}
          </Section>
          {ongoing && viewer.canInvestigate && (
            <Section title="記録を足す">
              <RecordForm key={version} investigationId={investigation.id} />
            </Section>
          )}
        </div>
        <div className="flex min-w-0 flex-col gap-5">
          <Section title="調べる対象">
            <FactList
              facts={[
                {
                  label: "顧客",
                  value: (
                    <Link
                      href={`/customers/${investigation.customer.id}`}
                      className={LINK}
                    >
                      {investigation.customer.name}
                    </Link>
                  ),
                },
                ...(investigation.inquiry
                  ? [
                      {
                        label: "問い合わせ",
                        value: (
                          <Link
                            href={`/inquiries/${investigation.inquiry.id}`}
                            className={LINK}
                          >
                            {investigation.inquiry.subject}
                          </Link>
                        ),
                      },
                    ]
                  : []),
                ...(investigation.requestId
                  ? [
                      {
                        label: "リクエストの記録",
                        value: <RequestLink id={investigation.requestId} />,
                      },
                    ]
                  : []),
                {
                  label: "開始",
                  value: formatDateTime(investigation.createdAt),
                },
              ]}
            />
          </Section>
          {viewer.canInvestigate &&
            (ongoing ? (
              <>
                <Section title="ほかの人に引き継ぐ">
                  <HandOverForm
                    key={version}
                    investigationId={investigation.id}
                    members={Object.fromEntries(
                      receivers.map(({ id, name }) => [id, name]),
                    )}
                  />
                </Section>
                <Section title="結論を出す">
                  <ConcludeForm
                    investigationId={investigation.id}
                    cause={investigation.cause ?? ""}
                    remedy={investigation.remedy ?? ""}
                    prevention={investigation.prevention ?? ""}
                  />
                </Section>
              </>
            ) : (
              <Section title="続きを調べる">
                <ReopenForm investigationId={investigation.id} />
              </Section>
            ))}
        </div>
      </div>
    </>
  );
}

type ConclusionProps = { investigation: Investigation; canWrite: boolean };

function Conclusion({ investigation, canWrite }: ConclusionProps) {
  return (
    <Section
      title="結論"
      note={
        investigation.concludedAt &&
        `${formatDateTime(investigation.concludedAt)}に終了`
      }
    >
      <FactList
        className="whitespace-pre-wrap"
        facts={[
          { label: "原因", value: investigation.cause },
          { label: "行った対応", value: investigation.remedy },
          {
            label: "再発を防ぐ案",
            value: investigation.prevention ?? "記録なし",
          },
        ]}
      />
      <div className="mt-5 border-t pt-4 text-sm">
        {investigation.articles.map((article) => (
          <p key={article.id}>
            ナレッジ：
            <Link href={`/articles/${article.id}`} className={LINK}>
              {article.title}
            </Link>
          </p>
        ))}
        {investigation.articles.length === 0 &&
          (canWrite ? (
            <Link
              href={`/articles/new?investigation=${investigation.id}`}
              className={buttonVariants({ variant: "outline" })}
            >
              ナレッジの記事にする
            </Link>
          ) : (
            <p className="text-muted-foreground">
              この調査から作った記事はありません。
            </p>
          ))}
      </div>
    </Section>
  );
}

type EntriesProps = {
  entries: Investigation["entries"];
  erase?: FormAction;
};

function Entries({ entries, erase }: EntriesProps) {
  return (
    <ol className="divide-y">
      {entries.map((entry) => (
        <li key={entry.id} className="py-4 first:pt-0 last:pb-0">
          <p className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
            <Badge variant="outline" className={ENTRY_KINDS[entry.kind].tone}>
              {ENTRY_KINDS[entry.kind].label}
            </Badge>
            <span>
              {entry.authorName}
              {entry.handedToName && ` → ${entry.handedToName}`}
            </span>
            {formatDateTime(entry.createdAt)}
          </p>
          <p className="mt-2 leading-7 break-words whitespace-pre-wrap">
            {entry.body}
          </p>
          {erase && <EraseForm id={entry.id} action={erase} />}
        </li>
      ))}
    </ol>
  );
}

async function loadInvestigation(id: string) {
  try {
    return await executeAsViewer(InvestigationQuery, { id });
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
