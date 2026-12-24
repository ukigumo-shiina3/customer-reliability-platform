"use client";

import { useRouter } from "next/navigation";
import { useEffect } from "react";
import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { useActionForm } from "@/lib/use-action-form";
import { rerunJob } from "./actions";

type Props = { eventId: string; jobLabel: string; customerName: string };

export function RerunForm({ eventId, jobLabel, customerName }: Props) {
  const { state, pending, formProps } = useActionForm(rerunJob);
  return (
    <form {...formProps} className="mt-4 flex flex-col gap-4 text-sm">
      <input type="hidden" name="eventId" value={eventId} />
      <label className="flex flex-col gap-1.5 font-medium">
        再実行する理由
        <Textarea name="reason" required maxLength={1000} />
      </label>
      <label className="flex items-start gap-2 leading-6">
        <input
          type="checkbox"
          name="confirmed"
          value="1"
          required
          className="mt-1 size-4 shrink-0 accent-primary"
        />
        {customerName}の「{jobLabel}」を、もう一度実行してよいことを確認しました
      </label>
      <FormError state={state} />
      <Button type="submit" disabled={pending} className="self-start">
        {pending ? "受け付けています…" : "再実行する"}
      </Button>
    </form>
  );
}

const INTERVAL = 2_000;
const MAX_REFRESHES = 30;

/** Keeps the page up to date while the job runs, but not forever. */
export function RefreshWhileRunning() {
  const router = useRouter();
  useEffect(() => {
    let count = 0;
    const timer = setInterval(() => {
      count += 1;
      if (count >= MAX_REFRESHES) clearInterval(timer);
      router.refresh();
    }, INTERVAL);
    return () => clearInterval(timer);
  }, [router]);
  return null;
}
