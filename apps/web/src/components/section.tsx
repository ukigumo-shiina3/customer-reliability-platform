import { type ReactNode, useId } from "react";
import { cn } from "@/lib/utils";

type Props = {
  title: string;
  note?: ReactNode;
  className?: string;
  children: ReactNode;
};

/** A titled block of a page. */
export function Section({ title, note, className, children }: Props) {
  const id = useId();
  return (
    <section
      aria-labelledby={id}
      className={cn("min-w-0 rounded-xl border bg-card p-5", className)}
    >
      <h2 id={id} className="font-semibold">
        {title}
      </h2>
      {note && <p className="mt-1 text-sm text-muted-foreground">{note}</p>}
      <div className="mt-4">{children}</div>
    </section>
  );
}
