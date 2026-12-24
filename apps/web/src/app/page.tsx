import { Suspense } from "react";
import { SystemStatus } from "@/features/system-status/system-status";
import { SystemStatusCard } from "@/features/system-status/system-status-card";

export default function Home() {
  return (
    <main className="mx-auto flex max-w-2xl flex-col gap-8 px-6 py-16">
      <header className="flex flex-col gap-3">
        <h1 className="text-2xl font-semibold tracking-tight">
          Customer Reliability Platform
        </h1>
        <p className="leading-7 text-slate-600">
          顧客のつまずきを根拠つきで見つけ、調査から再発防止までをつなぐCREの作業台です。現在は開発基盤のみが動作しています。
        </p>
      </header>
      <Suspense fallback={<SystemStatusCard state={{ kind: "loading" }} />}>
        <SystemStatus />
      </Suspense>
    </main>
  );
}
