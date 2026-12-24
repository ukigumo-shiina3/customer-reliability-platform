import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";

type Props = {
  page: number;
  pageCount: number;
  totalCount: number;
  hrefFor: (page: number) => string;
};

export function Pagination({ page, pageCount, totalCount, hrefFor }: Props) {
  return (
    <nav
      aria-label="ページ送り"
      className="mt-4 flex items-center justify-between gap-4 text-sm text-muted-foreground"
    >
      <p>
        全{totalCount}件{pageCount > 1 && `（${page} / ${pageCount}ページ）`}
      </p>
      {pageCount > 1 && (
        <div className="flex gap-2">
          <Step href={page > 1 ? hrefFor(page - 1) : undefined}>前へ</Step>
          <Step href={page < pageCount ? hrefFor(page + 1) : undefined}>
            次へ
          </Step>
        </div>
      )}
    </nav>
  );
}

function Step({ href, children }: { href?: string; children: string }) {
  const className = buttonVariants({ variant: "outline", size: "sm" });
  if (!href) {
    return (
      <span aria-disabled="true" className={`${className} opacity-50`}>
        {children}
      </span>
    );
  }
  return (
    <Link href={href} className={className}>
      {children}
    </Link>
  );
}
