"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

type Props = { token: string; action: FormAction };

export function ConfirmForm({ token, action }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <form
      {...formProps}
      className="flex flex-col items-start gap-3 rounded-xl border border-emerald-300 bg-emerald-50 p-5"
    >
      <input type="hidden" name="token" value={token} />
      <h2 className="font-semibold">問題は解決しましたか？</h2>
      <p className="leading-7">
        解決した場合は、下のボタンでお知らせください。解決していない場合は、続けてご連絡ください。
      </p>
      <FormError state={state} />
      <Button type="submit" disabled={pending}>
        {pending ? "送信しています…" : "解決しました"}
      </Button>
    </form>
  );
}

export function RequesterReplyForm({ token, action }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <form
      {...formProps}
      className="flex flex-col items-start gap-3 rounded-xl border bg-card p-5"
    >
      <input type="hidden" name="token" value={token} />
      <label className="flex w-full flex-col gap-2 font-semibold">
        続けて連絡する
        <Textarea
          name="body"
          required
          maxLength={5000}
          className="min-h-28 font-normal"
        />
      </label>
      <FormError state={state} />
      <Button type="submit" variant="outline" disabled={pending}>
        {pending ? "送信しています…" : "送信する"}
      </Button>
    </form>
  );
}
