"use client";

import { useState } from "react";
import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import type { IssueHandlingStatus } from "@/gql/graphql";
import { type FormAction, useActionForm } from "@/lib/use-action-form";
import { HANDLING_STATUSES } from "./labels";

type Props = {
  issueId: string;
  status: IssueHandlingStatus;
  assigneeId?: string;
  outcome: string;
  /** Names by member id. */
  members: Record<string, string>;
  action: FormAction;
};

export function HandleForm(props: Props) {
  const { state, pending, formProps } = useActionForm(props.action);
  const [status, setStatus] = useState(props.status);
  const finishing = status === "DONE" || status === "DISMISSED";

  return (
    <form {...formProps} className="flex flex-col gap-4">
      <input type="hidden" name="issueId" value={props.issueId} />
      <SelectField
        label="担当者"
        name="assigneeId"
        options={props.members}
        defaultValue={props.assigneeId}
        emptyLabel="未定"
      />
      <fieldset className="text-sm">
        <legend className="font-medium">状況</legend>
        <div className="mt-2 flex flex-col gap-2">
          {Object.entries(HANDLING_STATUSES).map(([value, label]) => (
            <label key={value} className="flex items-center gap-2">
              <input
                type="radio"
                name="status"
                value={value}
                checked={status === value}
                onChange={() => setStatus(value as IssueHandlingStatus)}
                className="size-4 accent-primary"
              />
              {label}
            </label>
          ))}
        </div>
      </fieldset>
      <label className="flex flex-col gap-1.5 text-sm font-medium">
        {status === "DISMISSED" ? "対応しない理由" : "対応の結果"}
        <Textarea
          name="outcome"
          defaultValue={props.outcome}
          required={finishing}
          maxLength={5000}
          className="min-h-24"
        />
        <span className="font-normal text-muted-foreground">
          {finishing ? "終えるには入力が必要です。" : "途中経過も残せます。"}
        </span>
      </label>
      <FormError state={state} />
      <div className="flex items-center gap-3">
        <Button type="submit" disabled={pending}>
          {pending ? "保存しています…" : "保存する"}
        </Button>
        {state.status === "success" && !pending && (
          <p role="status" className="text-sm text-muted-foreground">
            保存しました
          </p>
        )}
      </div>
    </form>
  );
}
