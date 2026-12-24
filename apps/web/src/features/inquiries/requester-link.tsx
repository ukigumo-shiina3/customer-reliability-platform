"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";

/** Copies the address of the page for the person who asked. */
export function RequesterLink({ path }: { path: string }) {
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
    </div>
  );
}
