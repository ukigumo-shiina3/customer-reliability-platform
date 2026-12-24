import type { ReactNode } from "react";
import { cn } from "@/lib/utils";

type Props = {
  facts: { label: string; value: ReactNode }[];
  className?: string;
};

export function FactList({ facts, className }: Props) {
  return (
    <dl className={cn("flex flex-col gap-3 text-sm", className)}>
      {facts.map(({ label, value }) => (
        <div key={label} className="min-w-0">
          <dt className="text-muted-foreground">{label}</dt>
          <dd className="font-medium break-words">{value}</dd>
        </div>
      ))}
    </dl>
  );
}
