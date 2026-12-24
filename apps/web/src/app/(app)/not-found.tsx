import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";

export default function NotFound() {
  return (
    <div className="flex max-w-xl flex-col items-start gap-4">
      <h1 className="text-xl font-semibold">対象が見つかりません</h1>
      <p className="leading-7 text-muted-foreground">
        削除されたか、URLが間違っている可能性があります。
      </p>
      <Link href="/" className={buttonVariants()}>
        ホームへ戻る
      </Link>
    </div>
  );
}
