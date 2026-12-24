"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { useActionForm } from "@/lib/use-action-form";
import { startInvestigation } from "./actions";

type Props =
  | { inquiryId: string }
  | { customerId: string; title: string; requestId: string };

/** One button; what to investigate comes from the page it is on. */
export function StartInvestigation(props: Props) {
  const { state, pending, formProps } = useActionForm(startInvestigation);
  return (
    <form {...formProps} className="flex flex-col items-start gap-3">
      {Object.entries(props).map(([name, value]) => (
        <input key={name} type="hidden" name={name} value={value} />
      ))}
      <Button type="submit" variant="outline" disabled={pending}>
        {pending ? "作成しています…" : "調査を始める"}
      </Button>
      <FormError state={state} />
    </form>
  );
}
