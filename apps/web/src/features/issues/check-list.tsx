import { CircleAlertIcon, CircleCheckIcon, CircleHelpIcon } from "lucide-react";
import type { CheckState, CustomerQuery } from "@/gql/graphql";

const STATES: Record<
  CheckState,
  { label: string; icon: typeof CircleCheckIcon; tone: string }
> = {
  FOUND: { label: "当てはまる", icon: CircleAlertIcon, tone: "text-red-700" },
  UNKNOWN: { label: "判定不能", icon: CircleHelpIcon, tone: "text-amber-700" },
  CLEAR: {
    label: "当てはまらない",
    icon: CircleCheckIcon,
    tone: "text-emerald-700",
  },
};

const ORDER: CheckState[] = ["FOUND", "UNKNOWN", "CLEAR"];

type Check = CustomerQuery["customer"]["checks"][number];

/** Every check with its answer, so that "nothing found" can be told from "not known". */
export function CheckList({ checks }: { checks: Check[] }) {
  const sorted = checks.toSorted(
    (a, b) => ORDER.indexOf(a.state) - ORDER.indexOf(b.state),
  );
  return (
    <ul className="grid gap-x-8 gap-y-4 text-sm md:grid-cols-2">
      {sorted.map((check) => {
        const { label, icon: Icon, tone } = STATES[check.state];
        return (
          <li key={check.kind} className="flex gap-2.5">
            <Icon
              aria-hidden="true"
              className={`mt-0.5 size-4 shrink-0 ${tone}`}
            />
            <div className="min-w-0">
              <p>
                <span className="font-medium">{check.title}</span>
                <span className={`ml-2 whitespace-nowrap ${tone}`}>
                  {label}
                </span>
              </p>
              <p className="mt-0.5 leading-6 text-muted-foreground">
                {check.summary}
              </p>
            </div>
          </li>
        );
      })}
    </ul>
  );
}
