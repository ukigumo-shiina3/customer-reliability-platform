import { Suspense } from "react";
import { DemoNotice } from "@/components/demo-notice";
import { Account } from "@/features/shell/account";
import { Navigation } from "@/features/shell/navigation";

export default function AppLayout({ children }: LayoutProps<"/">) {
  return (
    <div className="min-h-dvh md:grid md:grid-cols-[15rem_1fr]">
      <header className="flex flex-col gap-3 border-slate-200 bg-white p-4 max-md:border-b md:sticky md:top-0 md:h-dvh md:gap-6 md:border-r">
        <p className="px-3 text-sm font-semibold max-md:px-0">
          Customer Reliability Platform
        </p>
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
