import type { ActionState } from "@/lib/action-state";

export function FormError({ state }: { state: ActionState }) {
  if (state.status !== "error") return null;
  return (
    <p role="alert" className="text-sm leading-6 text-destructive">
      {state.message}
    </p>
  );
}
