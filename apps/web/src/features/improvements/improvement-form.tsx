"use client";

import { useState } from "react";
import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import type {
  ImprovementKind,
  ImprovementPriority,
  ImprovementStatus,
  InquiryCategory,
} from "@/gql/graphql";
import { useActionForm } from "@/lib/use-action-form";
import { saveImprovement } from "./actions";
import { KINDS, PRIORITIES, STATUSES } from "./labels";

type Values = {
  id: string;
  title: string;
  kind: ImprovementKind;
  priority: ImprovementPriority;
  status: ImprovementStatus;
  category: InquiryCategory;
  keyword?: string | null;
  expectedEffect: string;
  result?: string | null;
  doneOn?: string | null;
  assignee?: { id: string } | null;
};

type Props = {
  values?: Partial<Values>;
  /** Names by member id. */
  members: Record<string, string>;
};

export function ImprovementForm({ values = {}, members }: Props) {
  const { state, pending, formProps } = useActionForm(saveImprovement);
  const [status, setStatus] = useState(values.status ?? "PLANNED");
  return (
    <form {...formProps} className="flex flex-col gap-5 text-sm">
      <input type="hidden" name="improvementId" value={values.id ?? ""} />
      <label className="flex flex-col gap-1.5 font-medium">
        行うこと
        <Input
          name="title"
          defaultValue={values.title}
          required
          maxLength={200}
        />
      </label>
      <div className="flex flex-wrap gap-5">
        <SelectField
          label="施策の種類"
          name="kind"
          options={KINDS}
          defaultValue={values.kind}
          emptyLabel="選んでください"
        />
        <SelectField
          label="優先度"
          name="priority"
          options={PRIORITIES}
          defaultValue={values.priority ?? "MEDIUM"}
        />
        <SelectField
          label="担当者"
          name="assigneeId"
          options={members}
          defaultValue={values.assignee?.id}
          emptyLabel="未定"
        />
      </div>
      <fieldset className="flex flex-wrap items-end gap-5 rounded-lg border p-4">
        <legend className="px-1 font-medium">減らしたい問い合わせ</legend>
        <SelectField
          label="問い合わせの種類"
          name="category"
          options={INQUIRY_CATEGORIES}
          defaultValue={values.category}
          emptyLabel="選んでください"
        />
        <label className="flex min-w-48 flex-1 flex-col gap-1.5 font-medium">
          含まれる語（省略できます）
          <Input
            name="keyword"
            defaultValue={values.keyword ?? ""}
            maxLength={100}
          />
        </label>
      </fieldset>
      <label className="flex flex-col gap-1.5 font-medium">
        期待する効果
        <Textarea
          name="expectedEffect"
          defaultValue={values.expectedEffect}
          required
          maxLength={2000}
        />
      </label>
      <fieldset>
        <legend className="font-medium">状況</legend>
        <div className="mt-2 flex flex-wrap gap-x-5 gap-y-2">
          {Object.entries(STATUSES).map(([value, label]) => (
            <label key={value} className="flex items-center gap-2">
              <input
                type="radio"
                name="status"
                value={value}
                checked={status === value}
                onChange={() => setStatus(value as ImprovementStatus)}
                className="size-4 accent-primary"
              />
              {label}
            </label>
          ))}
        </div>
      </fieldset>
      {status === "DONE" && (
        <label className="flex flex-col gap-1.5 self-start font-medium">
          行った日
          <Input
            type="date"
            name="doneOn"
            defaultValue={values.doneOn ?? ""}
            required
          />
        </label>
      )}
      <label className="flex flex-col gap-1.5 font-medium">
        わかったこと（省略できます）
        <Textarea
          name="result"
          defaultValue={values.result ?? ""}
          maxLength={2000}
        />
      </label>
      <FormError state={state} />
      <Button type="submit" disabled={pending} className="self-start">
        {pending ? "保存しています…" : "保存する"}
      </Button>
    </form>
  );
}
