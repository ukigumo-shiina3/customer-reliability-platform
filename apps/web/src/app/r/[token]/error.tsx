"use client";

import { LoadError } from "@/components/load-error";

export default function RequesterError({ retry }: { retry: () => void }) {
  return (
    <main className="mx-auto max-w-2xl px-4 py-10">
      <LoadError retry={retry} />
    </main>
  );
}
