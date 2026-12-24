"use client";

import { FormError } from "@/components/form-error";
import { SelectField } from "@/components/select-field";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { INQUIRY_CATEGORIES } from "@/features/inquiries/labels";
import type { ArticleAudience, InquiryCategory } from "@/gql/graphql";
import { useActionForm } from "@/lib/use-action-form";
import { saveArticle } from "./actions";
import { AUDIENCES } from "./labels";

type Props = {
  articleId?: string;
  investigationId?: string;
  title?: string;
  body?: string;
  category?: InquiryCategory;
  audience?: ArticleAudience;
  published?: boolean;
};

export function ArticleForm({
  articleId = "",
  investigationId = "",
  title,
  body,
  category,
  audience = "INTERNAL",
  published = false,
}: Props) {
  const { state, pending, formProps } = useActionForm(saveArticle);
  return (
    <form
      {...formProps}
      className="flex max-w-3xl flex-col gap-5 rounded-xl border bg-card p-5 text-sm"
    >
      <input type="hidden" name="articleId" value={articleId} />
      <input type="hidden" name="investigationId" value={investigationId} />
      <label className="flex flex-col gap-1.5 font-medium">
        題名
        <Input name="title" defaultValue={title} required maxLength={200} />
      </label>
      <label className="flex flex-col gap-1.5 font-medium">
        本文
        <Textarea
          name="body"
          defaultValue={body}
          required
          maxLength={20000}
          className="min-h-64 leading-7"
        />
      </label>
      <div className="flex flex-wrap gap-5">
        <SelectField
          label="種類"
          name="category"
          options={INQUIRY_CATEGORIES}
          defaultValue={category}
          emptyLabel="選んでください"
        />
        <SelectField
          label="使う範囲"
          name="audience"
          options={AUDIENCES}
          defaultValue={audience}
        />
      </div>
      <p className="leading-6 text-muted-foreground">
        顧客の名前や個人の情報は書かないでください。「顧客に伝えてよい」記事には、社内だけの事情も書かないでください。
      </p>
      <label className="flex items-center gap-2 font-medium">
        <input
          type="checkbox"
          name="published"
          value="1"
          defaultChecked={published}
          className="size-4 accent-primary"
        />
        公開する（問い合わせの画面で、参考として表示します）
      </label>
      <FormError state={state} />
      <Button type="submit" disabled={pending} className="self-start">
        {pending ? "保存しています…" : "保存する"}
      </Button>
    </form>
  );
}
