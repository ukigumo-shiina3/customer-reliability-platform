"use client";

import { useRouter } from "next/navigation";
import { useEffect } from "react";

const INTERVAL = 2_000;
const MAX_REFRESHES = 60;

/** Keeps a page up to date while a job in the background runs, but not forever. */
export function RefreshWhileRunning() {
  const router = useRouter();
  useEffect(() => {
    let count = 0;
    const timer = setInterval(() => {
      count += 1;
      if (count >= MAX_REFRESHES) clearInterval(timer);
      router.refresh();
    }, INTERVAL);
    return () => clearInterval(timer);
  }, [router]);
  return null;
}
