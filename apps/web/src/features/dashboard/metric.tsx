import { formatDuration, formatPercent } from "@/lib/format";

type Metric = { value?: number | null; excluded?: number };

type Props = {
  label: string;
  metric: Metric;
  kind: "percent" | "duration";
  note: string;
};

/** A figure with what it was computed from. Nothing to measure is not shown as zero. */
export function MetricValue({ label, metric, kind, note }: Props) {
  const { value, excluded = 0 } = metric;
  const format = kind === "percent" ? formatPercent : formatDuration;
  return (
    <div>
      <dt className="text-sm">{label}</dt>
      <dd>
        <span className="mt-1 block text-2xl font-semibold">
          {value == null ? "データなし" : format(value)}
        </span>
        {value != null && (
          <span className="mt-1 block text-sm text-muted-foreground">
            {note}
          </span>
        )}
        {excluded > 0 && <Excluded count={excluded} />}
      </dd>
    </div>
  );
}

export function Excluded({ count }: { count: number }) {
  return (
    <span className="block text-sm text-amber-800">
      データがない{count}社を除く
    </span>
  );
}
