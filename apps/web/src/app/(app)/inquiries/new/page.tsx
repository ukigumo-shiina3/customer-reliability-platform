import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { CreateInquiry } from "@/features/inquiries/create-inquiry";

export const metadata: Metadata = { title: "問い合わせの登録" };

export default function NewInquiryPage({
  searchParams,
}: PageProps<"/inquiries/new">) {
  return (
    <>
      <PageHeader
        title="問い合わせの登録"
        description="電話やメールで受けた内容を記録します。"
      />
      <Suspense fallback={<Loading />}>
        <CreateInquiry searchParams={searchParams} />
      </Suspense>
    </>
  );
}
