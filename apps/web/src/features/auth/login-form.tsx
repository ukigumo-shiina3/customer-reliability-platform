"use client";

import { type FormAction, useActionForm } from "@/lib/use-action-form";

const INPUT =
  "h-10 rounded-lg border border-slate-300 bg-white px-3 text-base outline-none focus-visible:border-blue-600 focus-visible:ring-3 focus-visible:ring-blue-600/20 sm:text-sm";

export function LoginForm({ action }: { action: FormAction }) {
  const { state, pending, formProps } = useActionForm(action);

  return (
    <form {...formProps} className="flex flex-col gap-5">
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        メールアドレス
        <input
          name="emailAddress"
          type="email"
          autoComplete="username"
          required
          className={INPUT}
        />
      </label>
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        パスワード
        <input
          name="password"
          type="password"
          autoComplete="current-password"
          required
          className={INPUT}
        />
      </label>
      {state.status === "error" && (
        <p role="alert" className="text-sm leading-6 text-red-700">
          {state.message}
        </p>
      )}
      <button
        type="submit"
        disabled={pending}
        className="h-10 rounded-lg bg-blue-700 text-sm font-medium text-white outline-none hover:bg-blue-800 focus-visible:ring-3 focus-visible:ring-blue-600/40 disabled:opacity-60"
      >
        {pending ? "ログインしています…" : "ログイン"}
      </button>
    </form>
  );
}
