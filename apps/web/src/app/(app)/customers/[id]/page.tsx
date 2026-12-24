import type { Metadata } from "next";
import { Suspense } from "react";
import { BackLink } from "@/components/back-link";
import { Loading } from "@/components/loading";
import { CustomerDetail } from "@/features/customers/customer-detail";

export const metadata: Metadata = { title: "顧客の詳細" };

export default function CustomerPage({ params }: PageProps<"/customers/[id]">) {
  return (
    <>
      <BackLink href="/customers">顧客の一覧</BackLink>
      <Suspense fallback={<Loading />}>
        <CustomerDetail params={params} />
      </Suspense>
    </>
  );
}
