"use client";

export default function AppError({ retry }: { retry: () => void }) {
  return (
    <div role="alert" className="flex max-w-xl flex-col items-start gap-4">
      <h1 className="text-xl font-semibold">情報を取得できませんでした</h1>
      <p className="leading-7 text-slate-700">
        システムに接続できないため、現在の状態を確認できません。時間をおいてもう一度お試しください。
      </p>
      <button
        type="button"
        onClick={retry}
        className="h-10 rounded-lg bg-blue-700 px-4 text-sm font-medium text-white outline-none hover:bg-blue-800 focus-visible:ring-3 focus-visible:ring-blue-600/40"
      >
        もう一度読み込む
      </button>
    </div>
  );
}
