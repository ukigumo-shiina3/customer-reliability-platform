"use client";

import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import type { InquiryCategory } from "@/gql/graphql";
import { type FormAction, useActionForm } from "@/lib/use-action-form";
import { INQUIRY_CATEGORIES } from "./labels";

type OrganizeProps = {
  inquiryId: string;
  category: InquiryCategory;
  assigneeId?: string;
  /** Names by member id. */
  members: Record<string, string>;
  action: FormAction;
};

export function OrganizeForm(props: OrganizeProps) {
  const { state, pending, formProps } = useActionForm(props.action);
  return (
    <form {...formProps} className="flex flex-col gap-3">
      <input type="hidden" name="inquiryId" value={props.inquiryId} />
      <SelectField
        label="担当者"
        name="assigneeId"
        options={props.members}
        defaultValue={props.assigneeId}
        emptyLabel="未定"
      />
      <SelectField
        label="種類"
        name="category"
        options={INQUIRY_CATEGORIES}
        defaultValue={props.category}
      />
      <FormError state={state} />
      <div className="flex items-center gap-3">
        <Button type="submit" variant="outline" disabled={pending}>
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

export function CloseForm({
  inquiryId,
  action,
}: {
  inquiryId: string;
  action: FormAction;
}) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <details className="text-sm">
      <summary className="cursor-pointer text-muted-foreground">
        確認がないまま終了する
      </summary>
      <form {...formProps} className="mt-3 flex flex-col gap-3">
        <input type="hidden" name="inquiryId" value={inquiryId} />
        <p className="leading-6 text-muted-foreground">
          返信が途絶えた場合などに使います。「解決」の件数には含めません。
        </p>
        <Textarea
          name="reason"
          required
          maxLength={5000}
          aria-label="終了する理由（社内メモに残ります）"
          placeholder="終了する理由（社内メモに残ります）"
        />
        <FormError state={state} />
        <Button
          type="submit"
          variant="outline"
          disabled={pending}
          className="self-start"
        >
          {pending ? "終了しています…" : "対応を終了する"}
        </Button>
      </form>
    </details>
  );
}
