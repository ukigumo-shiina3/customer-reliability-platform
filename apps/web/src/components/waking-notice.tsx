import type { ApiState } from "@/lib/use-api-ready";

const TEXT: Partial<Record<ApiState, string>> = {
  waking:
    "準備中です。30秒〜1分ほどかかります。しばらく使われていなかったため、サーバーを起こしています。このままお待ちください。",
  slow: "いつもより時間がかかっています。あと数分かかることがあります。準備ができると、自動で使えるようになります。",
  woken: "準備ができました。",
  down: "サーバーにつながりません。時間をおいて、もう一度開いてください。",
};

export function WakingNotice({ state }: { state: ApiState }) {
  return (
    <div role="status" className="empty:hidden">
      {TEXT[state] && (
        <p className="flex gap-3 rounded-lg border border-blue-200 bg-blue-50 p-3 text-sm leading-6">
          {(state === "waking" || state === "slow") && (
            <span
              aria-hidden
              className="mt-1 size-4 shrink-0 animate-spin rounded-full border-2 border-blue-300 border-t-blue-700"
            />
          )}
          {TEXT[state]}
        </p>
      )}
    </div>
  );
}
