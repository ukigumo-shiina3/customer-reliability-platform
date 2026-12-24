"use client";

import { useState } from "react";
import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

/** Copies the address of the page for the person who asked. */
type Props = { inquiryId: string; path: string; renew: FormAction };

export function RequesterLink({ inquiryId, path, renew }: Props) {
  const { state, pending, formProps } = useActionForm(renew);
  const [result, setResult] = useState<"copied" | "failed">();

  async function copy() {
    try {
      await navigator.clipboard.writeText(
        new URL(path, window.location.origin).href,
      );
      setResult("copied");
    } catch {
      setResult("failed");
    }
  }

  return (
    <div className="flex flex-col items-start gap-2 text-sm">
      <p className="leading-6 text-muted-foreground">
        相手が回答を読み、解決を確認するためのページです。URLを知っている人は誰でも開けるので、本人にだけ送ってください。
      </p>
      <Button variant="outline" onClick={copy}>
        URLをコピーする
      </Button>
      <p role="status" className="text-muted-foreground empty:hidden">
        {result === "copied" && "コピーしました"}
        {result === "failed" && (
          <>
            コピーできませんでした。
            <a href={path} className="text-primary underline">
              ページを開いて
            </a>
            、アドレスをコピーしてください。
          </>
        )}
      </p>
      <details>
        <summary className="cursor-pointer text-muted-foreground">
          違う人に送ってしまったとき
        </summary>
        <form {...formProps} className="mt-2 flex flex-col items-start gap-2">
          <input type="hidden" name="inquiryId" value={inquiryId} />
          <p className="leading-6">
            これまでに送ったURLを使えなくし、新しいURLにします。本人には、新しいURLを送り直してください。
          </p>
          <FormError state={state} />
          <Button type="submit" variant="outline" disabled={pending}>
            今までのURLを使えなくする
          </Button>
          <p role="status" className="empty:hidden">
            {state.status === "success" && "新しいURLにしました"}
          </p>
        </form>
      </details>
    </div>
  );
}
