"use client";

import { type ReactNode, useState } from "react";
import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import type { RecordableEntryKind } from "@/gql/graphql";
import { type FormAction, useActionForm } from "@/lib/use-action-form";
import { conclude, handOver, recordEntry, reopen } from "./actions";
import { RECORDABLE_KINDS } from "./labels";

export function RecordForm({ investigationId }: { investigationId: string }) {
  const [kind, setKind] = useState<RecordableEntryKind>("FACT");
  return (
    <ActionForm
      action={recordEntry}
      investigationId={investigationId}
      submitLabel="記録する"
    >
      <fieldset className="text-sm">
        <legend className="sr-only">記録の種類</legend>
        <div className="flex flex-wrap gap-x-5 gap-y-2">
          {Object.entries(RECORDABLE_KINDS).map(([value, { label }]) => (
            <label key={value} className="flex items-center gap-2">
              <input
                type="radio"
                name="kind"
                value={value}
                checked={kind === value}
                onChange={() => setKind(value as RecordableEntryKind)}
                className="size-4 accent-primary"
              />
              {label}
            </label>
          ))}
        </div>
      </fieldset>
      <TextField label="内容" name="body" hint={RECORDABLE_KINDS[kind].hint} />
    </ActionForm>
  );
}

type HandOverProps = {
  investigationId: string;
  /** Names by member id. */
  members: Record<string, string>;
};

export function HandOverForm({ investigationId, members }: HandOverProps) {
  return (
    <ActionForm
      action={handOver}
      investigationId={investigationId}
      submitLabel="引き継ぐ"
    >
      <SelectField
        label="引き継ぐ相手"
        name="toMemberId"
        options={members}
        emptyLabel="選んでください"
      />
      <TextField
        label="伝えること"
        name="body"
        hint="わかっていること、まだわからないこと、次にしてほしいこと"
      />
    </ActionForm>
  );
}

type ConcludeProps = {
  investigationId: string;
  cause: string;
  remedy: string;
  prevention: string;
};

export function ConcludeForm({ investigationId, ...before }: ConcludeProps) {
  return (
    <ActionForm
      action={conclude}
      investigationId={investigationId}
      submitLabel="調査を終える"
    >
      <TextField label="原因" name="cause" defaultValue={before.cause} />
      <TextField
        label="行った対応"
        name="remedy"
        defaultValue={before.remedy}
      />
      <TextField
        label="再発を防ぐ案（任意）"
        name="prevention"
        defaultValue={before.prevention}
        required={false}
      />
    </ActionForm>
  );
}

export function ReopenForm({ investigationId }: { investigationId: string }) {
  return (
    <ActionForm
      action={reopen}
      investigationId={investigationId}
      submitLabel="調査を再開する"
    >
      <TextField label="再開する理由" name="reason" />
    </ActionForm>
  );
}

type ActionFormProps = {
  action: FormAction;
  investigationId: string;
  submitLabel: string;
  children: ReactNode;
};

function ActionForm(props: ActionFormProps) {
  const { state, pending, formProps } = useActionForm(props.action);
  return (
    <form {...formProps} className="flex flex-col gap-4">
      <input
        type="hidden"
        name="investigationId"
        value={props.investigationId}
      />
      {props.children}
      <FormError state={state} />
      <Button type="submit" disabled={pending} className="self-start">
        {pending ? "保存しています…" : props.submitLabel}
      </Button>
    </form>
  );
}

type TextFieldProps = {
  label: string;
  name: string;
  hint?: string;
  defaultValue?: string;
  required?: boolean;
};

function TextField({ label, hint, required = true, ...field }: TextFieldProps) {
  return (
    <label className="flex flex-col gap-1.5 text-sm font-medium">
      {label}
      <Textarea
        {...field}
        required={required}
        maxLength={5000}
        className="min-h-20"
      />
      {hint && (
        <span className="font-normal text-muted-foreground">{hint}</span>
      )}
    </label>
  );
}
