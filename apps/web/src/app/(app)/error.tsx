"use client";

import { Button } from "@/components/ui/button";

export default function AppError({ retry }: { retry: () => void }) {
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
