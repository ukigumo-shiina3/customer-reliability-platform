import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { Dashboard } from "@/features/dashboard/dashboard";

export default function Home() {
  return (
    <>
      <PageHeader
        title="ホーム"
        description="顧客と問い合わせの全体の状況です。"
      />
      <Suspense fallback={<Loading />}>
        <Dashboard />
      </Suspense>
    </>
  );
}
