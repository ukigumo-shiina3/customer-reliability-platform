"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

type Props = { id: string; action: FormAction };

/** Opened first, so that one click cannot remove anything. */
export function EraseForm({ id, action }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <details className="mt-2 text-sm">
      <summary className="cursor-pointer text-muted-foreground">
        内容を削除する
      </summary>
      <form {...formProps} className="mt-2 flex flex-col items-start gap-2">
        <input type="hidden" name="id" value={id} />
        <p className="leading-6">
          個人情報などを誤って書いたときに使います。元に戻せません。書いた人と日時は残ります。
        </p>
        <FormError state={state} />
        <Button type="submit" variant="destructive" disabled={pending}>
          {pending ? "削除しています…" : "元に戻せないことを確認して削除する"}
        </Button>
      </form>
    </details>
  );
}
