import Link from "next/link";
import { notFound } from "next/navigation";
import { FactList } from "@/components/fact-list";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import type { ImprovementQuery } from "@/gql/graphql";
import { formatDate } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";
import { ImprovementForm } from "./improvement-form";
import { KINDS, PRIORITIES, STATUSES } from "./labels";

const ImprovementQuery = graphql(`
  query Improvement($id: ID!) {
    improvement(id: $id) {
      id
      title
      kind
      priority
      status
      category
      keyword
      expectedEffect
      result
      doneOn
      assignee {
        id
        name
      }
      comparison {
        days
        before
        after
      }
      recentInquiries {
        id
        subject
        receivedAt
        customer {
          name
        }
      }
    }
    members {
      id
      name
    }
  }
`);

const MembersForImprovementQuery = graphql(`
  query MembersForImprovement {
    members {
      id
      name
    }
  }
`);

type Improvement = ImprovementQuery["improvement"];

export async function NewImprovement() {
  const { members } = await executeAsViewer(MembersForImprovementQuery, {});
  return (
    <div className="max-w-3xl rounded-xl border bg-card p-5">
      <ImprovementForm members={namesById(members)} />
    </div>
  );
}

type Props = { params: Promise<{ id: string }> };

export async function ImprovementDetail({ params }: Props) {
  const { id } = await params;
  const [{ improvement, members }, viewer] = await Promise.all([
    load(id),
    getViewer(),
  ]);

  return (
    <>
      <PageHeader
        title={improvement.title}
        description={STATUSES[improvement.status]}
      />
      <div className="grid items-start gap-5 lg:grid-cols-3">
        <div className="flex min-w-0 flex-col gap-5 lg:col-span-2">
          <Section title="前後の比較">
            <Comparison improvement={improvement} />
          </Section>
          {viewer.canManageImprovements ? (
            <Section title="内容">
              <ImprovementForm
                values={improvement}
                members={namesById(members)}
              />
            </Section>
          ) : (
            <Section title="内容">
              <FactList
                facts={[
                  { label: "施策の種類", value: KINDS[improvement.kind] },
                  { label: "優先度", value: PRIORITIES[improvement.priority] },
                  {
                    label: "担当者",
                    value: improvement.assignee?.name ?? "未定",
                  },
                  { label: "期待する効果", value: improvement.expectedEffect },
                  {
                    label: "わかったこと",
                    value: improvement.result ?? "まだありません",
                  },
                ]}
              />
            </Section>
          )}
        </div>
        <Section
          title="対象の問い合わせ"
          note={`「${INQUIRY_CATEGORIES[improvement.category]}」${improvement.keyword ? `で「${improvement.keyword}」を含むもの` : ""}。新しい順に5件まで表示します。`}
        >
          <ul className="flex flex-col gap-3 text-sm">
            {improvement.recentInquiries.map((inquiry) => (
              <li key={inquiry.id}>
                <Link
                  href={`/inquiries/${inquiry.id}`}
                  className="font-medium text-primary underline-offset-4 hover:underline"
                >
                  {inquiry.subject}
                </Link>
                <span className="block text-muted-foreground">
                  {inquiry.customer.name}・{formatDate(inquiry.receivedAt)}
                </span>
              </li>
            ))}
          </ul>
          {improvement.recentInquiries.length === 0 && (
            <p className="text-sm text-muted-foreground">ありません。</p>
          )}
        </Section>
      </div>
    </>
  );
}

function Comparison({ improvement }: { improvement: Improvement }) {
  const { comparison, doneOn } = improvement;
  if (!comparison || !doneOn) {
    return (
      <p className="text-sm leading-6 text-muted-foreground">
        {doneOn
          ? `${formatDate(doneOn)}に行いました。7日たつと、前後の件数を比べられます。`
          : "行った後に、対象の問い合わせの件数を前後で比べます。"}
      </p>
    );
  }
  const { days, before, after } = comparison;
  const change =
    after === before
      ? "変わっていません"
      : after < before
        ? `${before - after}件減りました`
        : `${after - before}件増えました`;
  return (
    <div className="text-sm leading-6">
      <p className="text-lg font-semibold">
        {before}件 → {after}件
        <span className="ml-3 text-base font-medium">{change}</span>
      </p>
      <p className="mt-2 text-muted-foreground">
        行った日（{formatDate(doneOn)}）の前{days}日間と、後{days}
        日間に受け付けた件数です。季節や顧客の数の変化も影響するため、この差がすべて施策の効果とは限りません。件数が少ないときは、とくに注意してください。
      </p>
    </div>
  );
}

function namesById(members: { id: string; name: string }[]) {
  return Object.fromEntries(members.map(({ id, name }) => [id, name]));
}

async function load(id: string) {
  try {
    return await executeAsViewer(ImprovementQuery, { id });
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
