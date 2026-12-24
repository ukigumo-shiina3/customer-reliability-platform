"use client";

import { type FormEvent, startTransition, useActionState } from "react";
import type { ActionState } from "@/lib/action-state";

export type FormAction = (
  previous: ActionState,
  form: FormData,
) => Promise<ActionState>;

/**
 * Runs a server action without React's automatic form reset, so that what the
 * user entered is still there when the action is refused. `action` remains as
 * the fallback until JavaScript has loaded.
 */
export function useActionForm(action: FormAction) {
  const [state, submit, pending] = useActionState(action, { status: "idle" });

  function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    startTransition(() => submit(form));
  }

  return { state, pending, formProps: { action: submit, onSubmit } };
}
