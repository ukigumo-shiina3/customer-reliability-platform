"use client";

import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { type FormAction, useActionForm } from "@/lib/use-action-form";
import { INQUIRY_CATEGORIES } from "./labels";

const FIELD = "flex flex-col gap-1.5 text-sm font-medium";

export function CreateInquiryForm({
  customerId,
  action,
}: {
  customerId: string;
  action: FormAction;
}) {
  const { state, pending, formProps } = useActionForm(action);
  return (
    <form
      {...formProps}
      className="flex max-w-2xl flex-col gap-5 rounded-xl border bg-card p-6"
    >
      <input type="hidden" name="customerId" value={customerId} />
      <label className={FIELD}>
        問い合わせた方の名前
        <Input name="requesterName" required maxLength={100} />
      </label>
      <label className={FIELD}>
        件名
        <Input name="subject" required maxLength={200} />
      </label>
      <SelectField
        label="種類"
        name="category"
        options={INQUIRY_CATEGORIES}
        emptyLabel="選んでください"
      />
      <label className={FIELD}>
        内容
        <Textarea name="body" required maxLength={5000} className="min-h-40" />
      </label>
      <label className={FIELD}>
        リクエストID（エラー画面に番号が出ている場合）
        <Input name="requestId" maxLength={255} />
      </label>
      <FormError state={state} />
      <Button type="submit" disabled={pending} className="self-start">
        {pending ? "登録しています…" : "登録する"}
      </Button>
    </form>
  );
}
