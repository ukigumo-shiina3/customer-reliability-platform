import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { CustomerList } from "@/features/customers/customer-list";

export const metadata: Metadata = { title: "顧客" };

export default function CustomersPage({
  searchParams,
}: PageProps<"/customers">) {
  return (
    <>
      <PageHeader
        title="顧客"
        description="サービスを利用している企業と、最近の利用状況です。"
      />
      <Suspense fallback={<Loading />}>
        <CustomerList searchParams={searchParams} />
      </Suspense>
    </>
  );
}
