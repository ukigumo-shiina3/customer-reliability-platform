"use client";

import { useRouter } from "next/navigation";
import { useEffect, useState, useTransition } from "react";

const PAUSE = 2_000;
const MAX_REFRESHES = 60;

/**
 * Keeps a page up to date while a job in the background runs, but not forever.
 * Each time waits for the last one, so that a slow server is not asked faster than it answers.
 */
export function RefreshWhileRunning() {
  const router = useRouter();
  const [refreshing, startRefresh] = useTransition();
  const [count, setCount] = useState(0);

  useEffect(() => {
    if (refreshing || count >= MAX_REFRESHES) return;
    const timer = setTimeout(() => {
      setCount((current) => current + 1);
      startRefresh(() => router.refresh());
    }, PAUSE);
    return () => clearTimeout(timer);
  }, [router, refreshing, count]);

  return null;
}
