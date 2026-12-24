import type { ReactNode } from "react";

type Props = {
  title: ReactNode;
  description?: ReactNode;
  children?: ReactNode;
};

/** The heading of a page. Children are actions, shown beside it. */
export function PageHeader({ title, description, children }: Props) {
  return (
    <div className="mb-6 flex flex-wrap items-start justify-between gap-4">
      <div>
        <h1 className="text-xl font-semibold text-balance">{title}</h1>
        {description && (
          <p className="mt-2 max-w-prose leading-7 text-muted-foreground">
            {description}
          </p>
        )}
      </div>
      {children}
    </div>
  );
}
