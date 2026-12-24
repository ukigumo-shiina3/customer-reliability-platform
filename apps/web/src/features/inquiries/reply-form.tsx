"use client";

import { useRef, useState } from "react";
import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

type Props = {
  inquiryId: string;
  action: FormAction;
  /** Proposed by the agent. Used only when the person asks for it. */
  draft?: string | null;
};

export function ReplyForm({ inquiryId, action, draft }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  const [kind, setKind] = useState<"reply" | "note">("reply");
  const body = useRef<HTMLTextAreaElement>(null);

  function insertDraft() {
    if (!body.current || !draft) return;
    setKind("reply");
    body.current.value = [body.current.value.trim(), draft]
      .filter(Boolean)
      .join("\n\n");
    body.current.focus();
  }

  const isNote = kind === "note";

  return (
    <form
      {...formProps}
      className="flex flex-col gap-3 rounded-xl border bg-card p-4"
    >
      <input type="hidden" name="inquiryId" value={inquiryId} />
      <fieldset className="flex flex-wrap gap-x-5 gap-y-2 text-sm">
        <legend className="sr-only">書き込みの種類</legend>
        {(["reply", "note"] as const).map((value) => (
          <label key={value} className="flex items-center gap-2 font-medium">
            <input
              type="radio"
              name="kind"
              value={value}
              checked={kind === value}
              onChange={() => setKind(value)}
              className="size-4 accent-primary"
            />
            {value === "reply" ? "相手に回答する" : "社内メモを残す"}
          </label>
        ))}
      </fieldset>
      {draft && (
        <Button
          type="button"
          variant="outline"
          onClick={insertDraft}
          className="self-start"
        >
          AIの下書きを入れる
        </Button>
      )}
      <Textarea
        ref={body}
        name="body"
        required
        maxLength={5000}
        rows={5}
        aria-label={isNote ? "社内メモの内容" : "回答の内容"}
        className={isNote ? "min-h-28 bg-amber-50" : "min-h-28"}
      />
      <FormError state={state} />
      <div className="flex flex-wrap items-center gap-3">
        <Button type="submit" disabled={pending}>
          {pending ? "送信しています…" : isNote ? "メモを残す" : "回答を送る"}
        </Button>
        <p className="text-sm text-muted-foreground">
          {isNote
            ? "相手には見えません。"
            : "相手の画面に表示され、状況は「確認待ち」になります。"}
        </p>
      </div>
    </form>
  );
}
