import type { ReactNode } from "react";

/** Shown in place of a list that has nothing in it. */
export function Empty({ children }: { children: ReactNode }) {
  return (
    <p className="rounded-xl border bg-card p-8 text-center text-muted-foreground">
      {children}
    </p>
  );
}
