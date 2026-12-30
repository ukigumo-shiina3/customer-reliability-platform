import type { Metadata } from "next";
import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";

export const metadata: Metadata = { title: "ページが見つかりません" };

/** For addresses that match no page. Missing records have their own, inside the menu. */
export default function NotFound() {
  return (
    <main className="mx-auto flex max-w-xl flex-col items-start gap-4 px-4 py-16">
      <h1 className="text-xl font-semibold">ページが見つかりません</h1>
      <p className="leading-7 text-muted-foreground">
        URLが間違っているか、ページがなくなった可能性があります。
      </p>
      <Link href="/" className={buttonVariants()}>
        ホームへ戻る
      </Link>
    </main>
  );
}
