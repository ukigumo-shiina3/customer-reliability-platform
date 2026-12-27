"use client";

import { useEffect } from "react";
import { Button } from "@/components/ui/button";
import { WakingNotice } from "@/components/waking-notice";
import { useApiReady } from "@/lib/use-api-ready";

/** Waits when the server is only asleep, and then loads the page again by itself. */
export function LoadError({ retry }: { retry: () => void }) {
  const state = useApiReady();
  useEffect(() => {
    if (state === "woken") retry();
  }, [state, retry]);

  if (state === "checking") return null;
  if (state === "waking" || state === "slow" || state === "woken") {
    return (
      <div className="max-w-xl">
        <WakingNotice state={state} />
      </div>
    );
  }
  return (
    <div role="alert" className="flex max-w-xl flex-col items-start gap-4">
      <h1 className="text-xl font-semibold">情報を取得できませんでした</h1>
      <p className="leading-7 text-slate-700">
        システムに接続できないため、現在の状態を確認できません。時間をおいてもう一度お試しください。
      </p>
      <Button onClick={retry}>もう一度読み込む</Button>
    </div>
  );
}
