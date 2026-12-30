import Link from "next/link";
import { Suspense } from "react";
import { DemoNotice } from "@/components/demo-notice";
import { Account } from "@/features/shell/account";
import { Navigation } from "@/features/shell/navigation";

export default function AppLayout({ children }: LayoutProps<"/">) {
  return (
    <div className="min-h-dvh md:grid md:grid-cols-[15rem_1fr]">
      <header className="flex flex-col gap-3 border-slate-200 bg-white p-4 max-md:border-b md:sticky md:top-0 md:h-dvh md:gap-6 md:border-r">
        <div className="flex items-baseline justify-between px-3 max-md:px-0">
          <p className="text-base font-semibold">コマリゴト</p>
          <Link
            href="/guide"
            target="_blank"
            className="text-sm text-primary underline-offset-4 hover:underline"
          >
            使い方
          </Link>
        </div>
        <Suspense>
          <Navigation />
        </Suspense>
        <div className="md:mt-auto">
          <Suspense
            fallback={
              <p className="text-sm text-slate-500">読み込んでいます…</p>
            }
          >
            <Account />
          </Suspense>
        </div>
      </header>
      <main className="min-w-0 px-4 py-8 md:px-10">
        <Suspense>
          <div className="mb-6 empty:hidden">
            <DemoNotice />
          </div>
        </Suspense>
        {children}
      </main>
    </div>
  );
}
