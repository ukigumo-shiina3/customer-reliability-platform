import Link from "next/link";
import { Section } from "@/components/section";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import { graphql } from "@/gql";
import { executeAsViewer } from "@/lib/session";
import { MetricValue } from "./metric";
import { RateList } from "./rate-list";
import { WeeklyInquiries } from "./weekly-inquiries";

const DashboardQuery = graphql(`
  query Dashboard {
    dashboard {
      customerCount
      customersWithoutData
      customersNeedingSupport
      unassignedIssues
      unfinishedInquiries
      unansweredInquiries
      firstReplyTime {
        value
        total
      }
      resolutionTime {
        value
        total
      }
      resolutionRate {
        value
        count
        total
        excluded
      }
      onboardingRate {
        value
        count
        total
        excluded
      }
      apiErrorRate {
        value
        count
        total
        excluded
      }
      batchFailureRate {
        value
        count
        total
        excluded
      }
      categories {
        category
        count
        resolutionRate {
          value
          count
          total
          excluded
        }
      }
      weeklyInquiries {
        startsOn
        endsOn
        count
      }
      features {
        key
        label
        rate {
          value
          count
          total
          excluded
        }
      }
    }
  }
`);

export async function Dashboard() {
  const { dashboard } = await executeAsViewer(DashboardQuery, {});

  return (
    <div className="flex flex-col gap-5">
      <ul className="grid gap-5 sm:grid-cols-2 xl:grid-cols-4">
        <Tile
          href="/customers?support=1"
          label="支援が必要な顧客"
          value={`${dashboard.customersNeedingSupport}社`}
          note={`全${dashboard.customerCount}社のうち`}
        />
        <Tile
          href="/issues?status=UNFINISHED"
          label="担当が決まっていない課題"
          value={`${dashboard.unassignedIssues}件`}
          note="終わっていない課題のうち"
        />
        <Tile
          href="/inquiries"
          label="未回答の問い合わせ"
          value={`${dashboard.unansweredInquiries}件`}
          note={`終わっていない${dashboard.unfinishedInquiries}件のうち`}
        />
        <Tile
          href="/customers?data=NOT_CURRENT"
          label="状態がわからない顧客"
          value={`${dashboard.customersWithoutData}社`}
          note="利用データが届かない顧客"
        />
      </ul>

      <div className="grid items-start gap-5 lg:grid-cols-2">
        <Section title="問い合わせへの対応" note="直近28日間">
          <dl className="grid gap-5 sm:grid-cols-3">
            <MetricValue
              label="最初の回答まで"
              metric={dashboard.firstReplyTime}
              kind="duration"
              note={`回答した${dashboard.firstReplyTime.total}件の中央値`}
            />
            <MetricValue
              label="解決まで"
              metric={dashboard.resolutionTime}
              kind="duration"
              note={`解決した${dashboard.resolutionTime.total}件の中央値`}
            />
            <MetricValue
              label="解決率"
              metric={dashboard.resolutionRate}
              kind="percent"
              note={`${dashboard.resolutionRate.total}件のうち${dashboard.resolutionRate.count}件`}
            />
          </dl>
          <p className="mt-4 text-sm leading-6 text-muted-foreground">
            解決率は、受付から7日以上たった問い合わせのうち、問い合わせた本人が解決を確認し、その後に再開していないものの割合です。
          </p>
        </Section>
        <Section title="問い合わせの件数" note="1週間ごと（直近8週間）">
          <WeeklyInquiries weeks={dashboard.weeklyInquiries} />
        </Section>

        <Section title="種類ごとの問い合わせ" note="直近28日間">
          {dashboard.categories.length > 0 ? (
            <Categories categories={dashboard.categories} />
          ) : (
            <p className="text-muted-foreground">問い合わせはありません。</p>
          )}
        </Section>
        <Section
          title="機能の利用率"
          note="契約に含む顧客のうち、直近28日間に1回以上使った割合（低い順）"
        >
          <RateList
            rates={dashboard.features.map(({ key, label, rate }) => ({
              key,
              label,
              rate,
              unit: "社",
            }))}
          />
        </Section>

        <Section title="初期設定と連携の状態" className="lg:col-span-2">
          <dl className="grid gap-5 sm:grid-cols-3">
            <MetricValue
              label="初期設定の完了率"
              metric={dashboard.onboardingRate}
              kind="percent"
              note={`契約から14日以上の${dashboard.onboardingRate.total}社のうち${dashboard.onboardingRate.count}社`}
            />
            <MetricValue
              label="APIの失敗率（24時間）"
              metric={dashboard.apiErrorRate}
              kind="percent"
              note={`${dashboard.apiErrorRate.total}回のうち${dashboard.apiErrorRate.count}回`}
            />
            <MetricValue
              label="自動処理の失敗率（7日間）"
              metric={dashboard.batchFailureRate}
              kind="percent"
              note={`${dashboard.batchFailureRate.total}回のうち${dashboard.batchFailureRate.count}回`}
            />
          </dl>
        </Section>
      </div>
      {dashboard.customersWithoutData > 0 && (
        <p className="text-sm text-muted-foreground">
          機能の利用率、初期設定、連携の割合からは、利用データが届いていない顧客を除いています。
        </p>
      )}
    </div>
  );
}

type TileProps = { href: string; label: string; value: string; note: string };

function Tile({ href, label, value, note }: TileProps) {
  return (
    <li>
      <Link
        href={href}
        className="block h-full rounded-xl border bg-card p-5 outline-none hover:border-primary focus-visible:ring-3 focus-visible:ring-ring/50"
      >
        <span className="block text-sm font-medium">{label}</span>
        <span className="mt-2 block text-3xl font-semibold">{value}</span>
        <span className="mt-1 block text-sm text-muted-foreground">{note}</span>
      </Link>
    </li>
  );
}

type Category = {
  category: keyof typeof INQUIRY_CATEGORIES;
  count: number;
  resolutionRate: { count?: number | null; total: number };
};

function Categories({ categories }: { categories: Category[] }) {
  return (
    <table className="w-full text-sm">
      <thead className="text-left text-muted-foreground">
        <tr className="border-b">
          <th scope="col" className="pb-2 font-normal">
            種類
          </th>
          <th
            scope="col"
            className="pb-2 pl-3 text-right font-normal whitespace-nowrap"
          >
            件数
          </th>
          <th
            scope="col"
            className="pb-2 pl-3 text-right font-normal whitespace-nowrap"
          >
            解決（7日以上経過分）
          </th>
        </tr>
      </thead>
      <tbody>
        {categories.map(({ category, count, resolutionRate }) => (
          <tr key={category} className="border-b last:border-0">
            <th scope="row" className="py-2 text-left font-normal">
              <Link
                href={`/inquiries?status=ALL&category=${category}`}
                className="text-primary underline-offset-4 hover:underline"
              >
                {INQUIRY_CATEGORIES[category]}
              </Link>
            </th>
            <td className="py-2 text-right tabular-nums">{count}件</td>
            <td className="py-2 text-right tabular-nums">
              {resolutionRate.total > 0
                ? `${resolutionRate.total}件中${resolutionRate.count}件`
                : "—"}
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
