import Link from "next/link";
import { Section } from "@/components/section";
import { buttonVariants } from "@/components/ui/button";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import type { ImprovementsQuery } from "@/gql/graphql";
import { executeAsViewer } from "@/lib/session";
import { CAUSES, KINDS, PRIORITIES, STATUSES } from "./labels";

const ImprovementsQuery = graphql(`
  query Improvements {
    inquiryTrends {
      ratedRuns
      helpfulRuns
      categories {
        category
        count
        previousCount
      }
      causes {
        cause
        count
      }
    }
    improvements {
      id
      title
      kind
      priority
      status
      category
      assignee {
        name
      }
    }
  }
`);

export async function ImprovementList() {
  const [{ inquiryTrends, improvements }, viewer] = await Promise.all([
    executeAsViewer(ImprovementsQuery, {}),
    getViewer(),
  ]);

  return (
    <div className="flex flex-col gap-5">
      <div className="grid items-start gap-5 lg:grid-cols-2">
        <Section
          title="多い問い合わせ"
          note="直近28日間の件数。かっこ内は、その前の28日間です。"
        >
          <Categories categories={inquiryTrends.categories} />
        </Section>
        <Section
          title="AIの下書きが役立たなかった原因"
          note={`直近28日間に担当者が評価した${inquiryTrends.ratedRuns}件のうち、役立ったのは${inquiryTrends.helpfulRuns}件です。`}
        >
          {inquiryTrends.causes.length > 0 ? (
            <ul className="divide-y text-sm">
              {inquiryTrends.causes.map(({ cause, count }) => (
                <li key={cause} className="flex justify-between gap-4 py-2">
                  {CAUSES[cause]}
                  <span className="tabular-nums">{count}件</span>
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-sm text-muted-foreground">
              まだ記録がありません。問い合わせの画面で、AIの調査を評価すると集まります。
            </p>
          )}
        </Section>
      </div>
      <Section title="改善施策">
        {viewer.canManageImprovements && (
          <Link
            href="/improvements/new"
            className={buttonVariants({ variant: "outline" })}
          >
            施策を立てる
          </Link>
        )}
        <ul className="mt-4 divide-y text-sm">
          {improvements.map((improvement) => (
            <li key={improvement.id} className="py-3 leading-6">
              <Link
                href={`/improvements/${improvement.id}`}
                className="text-base font-medium break-words text-primary underline-offset-4 hover:underline"
              >
                {improvement.title}
              </Link>
              <p className="text-muted-foreground">
                {STATUSES[improvement.status]}・優先度
                {PRIORITIES[improvement.priority]}・{KINDS[improvement.kind]}
                ・対象は「{INQUIRY_CATEGORIES[improvement.category]}」・担当：
                {improvement.assignee?.name ?? "未定"}
              </p>
            </li>
          ))}
        </ul>
        {improvements.length === 0 && (
          <p className="text-sm text-muted-foreground">まだありません。</p>
        )}
      </Section>
    </div>
  );
}

type Categories = ImprovementsQuery["inquiryTrends"]["categories"];

function Categories({ categories }: { categories: Categories }) {
  if (categories.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">問い合わせはありません。</p>
    );
  }
  return (
    <ul className="divide-y text-sm">
      {categories.map(({ category, count, previousCount }) => (
        <li key={category} className="flex justify-between gap-4 py-2">
          {INQUIRY_CATEGORIES[category]}
          <span className="tabular-nums">
            {count}件
            <span className="text-muted-foreground">（{previousCount}件）</span>
          </span>
        </li>
      ))}
    </ul>
  );
}
