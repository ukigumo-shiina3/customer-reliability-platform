"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { useActionForm } from "@/lib/use-action-form";
import { startAgentRun } from "./actions";

type Props = { inquiryId: string; again: boolean };

export function StartAgentRun({ inquiryId, again }: Props) {
  const { state, pending, formProps } = useActionForm(startAgentRun);
  return (
    <form {...formProps} className="flex flex-col items-start gap-3">
      <input type="hidden" name="inquiryId" value={inquiryId} />
      <Button type="submit" variant="outline" disabled={pending}>
        {again ? "もう一度調べる" : "AIに調べてもらう"}
      </Button>
      <FormError state={state} />
    </form>
  );
}
