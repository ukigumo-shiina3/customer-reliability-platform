"use client";

import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  ReferenceArea,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import type { CustomerQuery } from "@/gql/graphql";
import { formatDay } from "@/lib/format";

type UsageDay = CustomerQuery["customer"]["usageDays"][number];

const BAR = "#1d4ed8";
const BAR_PARTIAL = "#93b4f5";
const UNKNOWN = "#fde68a";

/** Logins per day. Days without data are shaded, so they do not look like zero. */
export function UsageChart({ days }: { days: UsageDay[] }) {
  const unknown = days.filter((day) => day.coverage === "NONE");

  return (
    <figure>
      <ul className="mb-3 flex flex-wrap gap-x-4 gap-y-1 text-sm text-muted-foreground">
        <Legend color={BAR}>ログイン回数</Legend>
        {days.some((day) => day.coverage === "PARTIAL") && (
          <Legend color={BAR_PARTIAL}>集計の途中</Legend>
        )}
        {unknown.length > 0 && (
          <Legend color={UNKNOWN}>
            データが届いていない（0回とは限らない）
          </Legend>
        )}
      </ul>
      <div aria-hidden="true" className="h-52">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart
            data={days}
            accessibilityLayer={false}
            margin={{ top: 4, right: 0, bottom: 0, left: 0 }}
          >
            <CartesianGrid vertical={false} stroke="var(--border)" />
            <XAxis
              dataKey="date"
              tickFormatter={formatDay}
              tickLine={false}
              axisLine={{ stroke: "var(--input)" }}
              minTickGap={24}
              tick={{ fontSize: 12, fill: "var(--muted-foreground)" }}
            />
            <YAxis
              allowDecimals={false}
              tickLine={false}
              axisLine={false}
              width={28}
              tick={{ fontSize: 12, fill: "var(--muted-foreground)" }}
            />
            {unknown.map((day) => (
              <ReferenceArea
                key={day.date}
                x1={day.date}
                x2={day.date}
                fill={UNKNOWN}
                fillOpacity={0.5}
              />
            ))}
            <Tooltip
              cursor={{ fill: "var(--muted)" }}
              content={({ active, payload }) => {
                const day = payload?.[0]?.payload as UsageDay | undefined;
                return active && day ? <DayTooltip day={day} /> : null;
              }}
            />
            <Bar
              dataKey="loginCount"
              radius={[4, 4, 0, 0]}
              maxBarSize={24}
              isAnimationActive={false}
            >
              {days.map((day) => (
                <Cell
                  key={day.date}
                  fill={day.coverage === "PARTIAL" ? BAR_PARTIAL : BAR}
                />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
      <details className="mt-3 text-sm">
        <summary className="cursor-pointer text-muted-foreground">
          表で見る
        </summary>
        <table className="mt-2 w-full max-w-md text-left">
          <thead>
            <tr className="border-b">
              <th scope="col" className="py-1 font-medium">
                日付
              </th>
              <th scope="col" className="py-1 font-medium">
                ログイン回数
              </th>
              <th scope="col" className="py-1 font-medium">
                利用した人数
              </th>
            </tr>
          </thead>
          <tbody>
            {days.toReversed().map((day) => (
              <tr key={day.date} className="border-b last:border-0">
                <th scope="row" className="py-1 font-normal">
                  {formatDay(day.date)}
                </th>
                {day.coverage === "NONE" ? (
                  <td colSpan={2} className="py-1 text-muted-foreground">
                    データなし
                  </td>
                ) : (
                  <>
                    <td className="py-1 tabular-nums">
                      {day.loginCount}回
                      {day.coverage === "PARTIAL" && "（途中）"}
                    </td>
                    <td className="py-1 tabular-nums">
                      {day.activeUserCount}人
                    </td>
                  </>
                )}
              </tr>
            ))}
          </tbody>
        </table>
      </details>
    </figure>
  );
}

function Legend({ color, children }: { color: string; children: string }) {
  return (
    <li className="flex items-center gap-1.5">
      <span
        aria-hidden="true"
        className="size-3 rounded-xs"
        style={{ backgroundColor: color }}
      />
      {children}
    </li>
  );
}

function DayTooltip({ day }: { day: UsageDay }) {
  return (
    <div className="rounded-lg border bg-card px-3 py-2 text-sm shadow-md">
      <p className="font-medium">{formatDay(day.date)}</p>
      {day.coverage === "NONE" ? (
        <p>データが届いていません</p>
      ) : (
        <p>
          ログイン{day.loginCount}回・{day.activeUserCount}人
          {day.coverage === "PARTIAL" && "（集計の途中）"}
        </p>
      )}
    </div>
  );
}
