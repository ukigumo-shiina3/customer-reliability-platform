import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { InquiryList } from "@/features/inquiries/inquiry-list";

export const metadata: Metadata = { title: "問い合わせ" };

export default function InquiriesPage({
  searchParams,
}: PageProps<"/inquiries">) {
  return (
    <>
      <PageHeader
        title="問い合わせ"
        description="新しいものから順に表示します。登録は、顧客の詳細画面から行います。"
      />
      <Suspense fallback={<Loading />}>
        <InquiryList searchParams={searchParams} />
      </Suspense>
    </>
  );
}
