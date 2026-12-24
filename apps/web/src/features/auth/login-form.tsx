"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

export function LoginForm({ action }: { action: FormAction }) {
  const { state, pending, formProps } = useActionForm(action);

  return (
    <form {...formProps} className="flex flex-col gap-5">
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        メールアドレス
        <Input
          name="emailAddress"
          type="email"
          autoComplete="username"
          required
        />
      </label>
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        パスワード
        <Input
          name="password"
          type="password"
          autoComplete="current-password"
          required
        />
      </label>
      <FormError state={state} />
      <Button type="submit" disabled={pending}>
        {pending ? "ログインしています…" : "ログイン"}
      </Button>
    </form>
  );
}
