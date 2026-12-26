"use client";

import { LoadError } from "@/components/load-error";

export default function AppError({ retry }: { retry: () => void }) {
  return <LoadError retry={retry} />;
}
