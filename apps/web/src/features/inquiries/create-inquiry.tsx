import Link from "next/link";
import { notFound } from "next/navigation";
import { buttonVariants } from "@/components/ui/button";
import { Empty } from "@/components/empty";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import type { SearchParams } from "@/lib/search-params";
import { readText } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { createInquiry } from "./actions";
import { CreateInquiryForm } from "./create-form";

const CustomerNameQuery = graphql(`
  query CustomerName($id: ID!) {
    customer(id: $id) {
      id
      name
    }
  }
`);

export async function CreateInquiry({
  searchParams,
}: {
  searchParams: Promise<SearchParams>;
}) {
  const customerId = readText((await searchParams).customer);
  if (!customerId) {
    return (
      <div className="flex flex-col items-start gap-4">
        <p>どの顧客からの問い合わせかを、先に選んでください。</p>
        <Link href="/customers" className={buttonVariants()}>
          顧客を選ぶ
        </Link>
      </div>
    );
  }

  const [customer, viewer] = await Promise.all([
    loadCustomer(customerId),
    getViewer(),
  ]);
  if (!viewer.canHandleInquiries) {
    return <Empty>問い合わせを登録する権限がありません。</Empty>;
  }
  return (
    <>
      <p className="mb-4">
        顧客：<span className="font-medium">{customer.name}</span>
      </p>
      <CreateInquiryForm customerId={customer.id} action={createInquiry} />
    </>
  );
}

async function loadCustomer(id: string) {
  try {
    return (await executeAsViewer(CustomerNameQuery, { id })).customer;
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}
