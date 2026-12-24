import Link from "next/link";
import { PageHeader } from "@/components/page-header";
import { buttonVariants } from "@/components/ui/button";

export default function Home() {
  return (
    <>
      <PageHeader
        title="ホーム"
        description="全体の状況をまとめたダッシュボードは、今後ここに表示します。"
      />
      <Link href="/customers" className={buttonVariants()}>
        顧客の一覧を見る
      </Link>
    </>
  );
}
