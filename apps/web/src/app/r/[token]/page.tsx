import type { Metadata } from "next";
import { Suspense } from "react";
import { Loading } from "@/components/loading";
import { RequesterInquiry } from "@/features/requester/requester-inquiry";

export const metadata: Metadata = {
  title: "お問い合わせ",
  // The address is what gives access, so it must not reach other sites or search engines.
  referrer: "no-referrer",
  robots: { index: false, follow: false },
};

export default function RequesterPage({ params }: PageProps<"/r/[token]">) {
  return (
    <main className="mx-auto max-w-2xl px-4 py-10">
      <Suspense fallback={<Loading />}>
        <RequesterInquiry params={params} />
      </Suspense>
    </main>
  );
}
