export type SystemStatusState =
  | { kind: "loading" }
  | { kind: "unreachable" }
  | { kind: "loaded"; databaseConnected: boolean; checkedAt: string };

const TONES = {
  ok: "bg-emerald-50 text-emerald-800 ring-emerald-600/20",
  bad: "bg-red-50 text-red-800 ring-red-600/20",
  unknown: "bg-slate-100 text-slate-700 ring-slate-500/20",
};

export function SystemStatusCard({ state }: { state: SystemStatusState }) {
  const { api, database } = summarize(state);

  return (
    <section
      aria-labelledby="system-status-heading"
      aria-busy={state.kind === "loading"}
      className="rounded-xl border border-slate-200 bg-white p-6 shadow-xs"
    >
      <h2 id="system-status-heading" className="font-semibold">
        システムの状態
      </h2>
      <dl className="mt-4 divide-y divide-slate-100">
        <Row label="API" {...api} />
        <Row label="データベース" {...database} />
      </dl>
      {state.kind === "unreachable" && (
        <p role="alert" className="mt-4 text-sm leading-6 text-red-800">
          APIに接続できません。APIサーバーが起動しているか確認してください。
        </p>
      )}
      {state.kind === "loaded" && (
        <p className="mt-4 text-sm text-slate-500">
          確認日時：
          <time dateTime={state.checkedAt}>
            {new Date(state.checkedAt).toLocaleString("ja-JP", {
              timeZone: "Asia/Tokyo",
            })}
          </time>
        </p>
      )}
    </section>
  );
}

type Status = { text: string; tone: keyof typeof TONES };

function summarize(state: SystemStatusState): { api: Status; database: Status } {
  switch (state.kind) {
    case "loading": {
      const checking: Status = { text: "確認中", tone: "unknown" };
      return { api: checking, database: checking };
    }
    case "unreachable":
      return {
        api: { text: "接続できません", tone: "bad" },
        // Without the API there is no evidence either way, so do not report a failure.
        database: { text: "判定不能", tone: "unknown" },
      };
    case "loaded":
      return {
        api: { text: "正常", tone: "ok" },
        database: state.databaseConnected
          ? { text: "正常", tone: "ok" }
          : { text: "接続できません", tone: "bad" },
      };
  }
}

function Row({ label, text, tone }: { label: string } & Status) {
  return (
    <div className="flex items-center justify-between py-3">
      <dt className="text-sm text-slate-600">{label}</dt>
      <dd
        className={`rounded-full px-2.5 py-1 text-xs font-medium ring-1 ring-inset ${TONES[tone]}`}
      >
        {text}
      </dd>
    </div>
  );
}
