import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { PageHeader } from "@/components/page-header";
import { ErrorList } from "@/features/errors/error-list";

export const metadata: Metadata = { title: "エラー" };

export default function ErrorsPage() {
  return (
    <>
      <PageHeader
        title="エラー"
        description="直近28日間のエラーと失敗した処理を、同じ内容ごとにまとめています。影響を受けた顧客が多い順です。"
      />
      <Suspense fallback={<Loading />}>
        <ErrorList />
      </Suspense>
    </>
  );
}
