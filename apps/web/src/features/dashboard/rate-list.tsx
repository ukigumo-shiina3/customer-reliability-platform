import { formatPercent } from "@/lib/format";

type Rate = {
  value?: number | null;
  count?: number | null;
  total: number;
  excluded: number;
};

type Props = {
  rates: { key: string; label: string; rate: Rate; unit: string }[];
};

/** One bar per item, all on the same scale from 0 to 100%. */
export function RateList({ rates }: Props) {
  return (
    <ul className="flex flex-col gap-4 text-sm">
      {rates.map(({ key, label, rate, unit }) => (
        <li key={key}>
          <div className="flex flex-wrap items-baseline justify-between gap-x-4">
            <span className="font-medium">{label}</span>
            <span className="tabular-nums">
              {rate.value == null ? (
                "データなし"
              ) : (
                <>
                  <span className="font-medium">
                    {formatPercent(rate.value)}
                  </span>
                  <span className="ml-2 text-muted-foreground">
                    {rate.total}
                    {unit}中{rate.count}
                    {unit}
                    {rate.excluded > 0 &&
                      `（データがない${rate.excluded}社を除く）`}
                  </span>
                </>
              )}
            </span>
          </div>
          <div aria-hidden="true" className="mt-1.5 h-2 rounded-full bg-muted">
            <div
              className="h-full rounded-full bg-primary"
              style={{ width: `${rate.value ?? 0}%` }}
            />
          </div>
        </li>
      ))}
    </ul>
  );
}
