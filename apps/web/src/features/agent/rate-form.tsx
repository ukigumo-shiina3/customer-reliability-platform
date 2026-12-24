"use client";

import { useState } from "react";
import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { CAUSES } from "@/features/improvements/labels";
import { useActionForm } from "@/lib/use-action-form";
import { rateAgentRun } from "./actions";

/** Asks whether the proposal helped, to find out what to improve. */
export function RateForm({ runId }: { runId: string }) {
  const { state, pending, formProps } = useActionForm(rateAgentRun);
  const [helpful, setHelpful] = useState<boolean>();
  return (
    <form {...formProps} className="flex flex-col items-start gap-3">
      <input type="hidden" name="runId" value={runId} />
      <fieldset>
        <legend className="font-medium">役立ちましたか</legend>
        <div className="mt-1 flex gap-5">
          {[true, false].map((value) => (
            <label key={String(value)} className="flex items-center gap-2">
              <input
                type="radio"
                name="helpful"
                value={value ? "1" : "0"}
                required
                checked={helpful === value}
                onChange={() => setHelpful(value)}
                className="size-4 accent-primary"
              />
              {value ? "はい" : "いいえ"}
            </label>
          ))}
        </div>
      </fieldset>
      {helpful === false && (
        <SelectField
          label="いちばんの原因"
          name="cause"
          options={CAUSES}
          emptyLabel="選んでください"
        />
      )}
      <FormError state={state} />
      {helpful !== undefined && (
        <Button type="submit" variant="outline" disabled={pending}>
          評価を残す
        </Button>
      )}
    </form>
  );
}
