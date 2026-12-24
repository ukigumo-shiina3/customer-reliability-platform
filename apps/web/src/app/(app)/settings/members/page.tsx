import type { Metadata } from "next";
import { Suspense } from "react";
import { MemberList } from "@/features/members/member-list";

export const metadata: Metadata = { title: "メンバー" };

export default function MembersPage() {
  return (
    <div className="max-w-4xl">
      <h1 className="text-xl font-semibold">メンバー</h1>
      <p className="mt-2 mb-6 leading-7 text-slate-700">
        この組織を利用している人と、それぞれの役割です。
      </p>
      <Suspense fallback={<p className="text-slate-500">読み込んでいます…</p>}>
        <MemberList />
      </Suspense>
    </div>
  );
}
