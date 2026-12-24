"use client";

import { FormError } from "@/components/form-error";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { DetectionQuery } from "@/gql/graphql";
import { type FormAction, useActionForm } from "@/lib/use-action-form";

type Props = {
  thresholds: DetectionQuery["detection"]["thresholds"];
  action: FormAction;
};

export function ThresholdsForm({ thresholds, action }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <form {...formProps} className="flex flex-col gap-4">
      {thresholds.map((threshold) => (
        <label
          key={threshold.key}
          className="flex flex-wrap items-center justify-between gap-x-6 gap-y-2 text-sm"
        >
          <span>
            <span className="font-medium">{threshold.label}</span>
            <span className="block text-muted-foreground">
              最初の設定は{threshold.default}
              {threshold.unit}
            </span>
          </span>
          <span className="flex items-center gap-2">
            <Input
              type="number"
              name={threshold.key}
              defaultValue={threshold.value}
              min={threshold.min}
              max={threshold.max}
              required
              className="w-24 text-right"
            />
            <span className="w-6">{threshold.unit}</span>
          </span>
        </label>
      ))}
      <FormError state={state} />
      <div className="flex items-center gap-3">
        <Button type="submit" disabled={pending}>
          {pending ? "保存しています…" : "保存する"}
        </Button>
        {state.status === "success" && !pending && (
          <p role="status" className="text-sm text-muted-foreground">
            保存しました。新しい条件で、顧客の状態を確認し直しています。
          </p>
        )}
      </div>
    </form>
  );
}
