"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

type Props = {
  member: { id: string; name: string; active: boolean };
  action: FormAction;
};

export function AccessForm({ member, action }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <form {...formProps} className="flex flex-col items-start gap-2">
      <input type="hidden" name="memberId" value={member.id} />
      <input type="hidden" name="active" value={member.active ? "" : "1"} />
      <Button
        type="submit"
        variant="outline"
        disabled={pending}
        aria-label={`${member.name}さんの利用を${member.active ? "止める" : "再開する"}`}
      >
        {member.active ? "利用を止める" : "利用を再開する"}
      </Button>
      <FormError state={state} />
    </form>
  );
}
