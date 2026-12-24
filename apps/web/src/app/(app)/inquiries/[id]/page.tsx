import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { InquiryDetail } from "@/features/inquiries/inquiry-detail";

export const metadata: Metadata = { title: "問い合わせの詳細" };

export default function InquiryPage({ params }: PageProps<"/inquiries/[id]">) {
  return (
    <>
      <BackLink href="/inquiries">問い合わせの一覧</BackLink>
      <Suspense fallback={<Loading />}>
        <InquiryDetail params={params} />
      </Suspense>
    </>
  );
}
