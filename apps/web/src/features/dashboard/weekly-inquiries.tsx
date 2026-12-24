"use client";

import {
  Bar,
  BarChart,
  LabelList,
  ResponsiveContainer,
  Tooltip,
  XAxis,
} from "recharts";
import type { DashboardQuery } from "@/gql/graphql";
import { formatDay, formatMonthDay } from "@/lib/format";

type Week = DashboardQuery["dashboard"]["weeklyInquiries"][number];

const TEXT = { fontSize: 12, fill: "var(--muted-foreground)" };

export function WeeklyInquiries({ weeks }: { weeks: Week[] }) {
  return (
    <figure>
      <div aria-hidden="true" className="h-48">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart
            data={weeks}
            accessibilityLayer={false}
            margin={{ top: 20, right: 0, bottom: 0, left: 0 }}
          >
            <XAxis
              dataKey="startsOn"
              tickFormatter={(date: string) => `${formatMonthDay(date)}〜`}
              tickLine={false}
              axisLine={{ stroke: "var(--input)" }}
              tick={TEXT}
            />
            <Tooltip
              cursor={{ fill: "var(--muted)" }}
              content={({ active, payload }) => {
                const week = payload?.[0]?.payload as Week | undefined;
                if (!active || !week) return null;
                return (
                  <div className="rounded-lg border bg-card px-3 py-2 text-sm shadow-md">
                    <p className="font-medium">{describe(week)}</p>
                    <p>{week.count}件</p>
                  </div>
                );
              }}
            />
            <Bar
              dataKey="count"
              fill="var(--primary)"
              radius={[4, 4, 0, 0]}
              maxBarSize={24}
              isAnimationActive={false}
            >
              <LabelList dataKey="count" position="top" {...TEXT} />
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
      <table className="sr-only">
        <caption>1週間ごとの問い合わせの件数</caption>
        <tbody>
          {weeks.map((week) => (
            <tr key={week.startsOn}>
              <th scope="row">{describe(week)}</th>
              <td>{week.count}件</td>
            </tr>
          ))}
        </tbody>
      </table>
    </figure>
  );
}

function describe(week: Week) {
  return `${formatDay(week.startsOn)}〜${formatDay(week.endsOn)}`;
}
