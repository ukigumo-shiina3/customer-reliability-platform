"use client";

import { useEffect, useState } from "react";

/**
 * checking: the first answer is still awaited
 * waking: the API does not answer yet, and is asked again and again
 * slow: the same, for longer than usual
 * woken: it answered after that
 * down: it did not answer for so long that waiting makes no sense
 */
export type ApiState =
  "checking" | "waking" | "slow" | "woken" | "ready" | "down";

const SOON_MS = 1_500;
const SLOW_MS = 100_000;
const PAUSE_MS = 2_000;
const GIVE_UP_MS = 5 * 60_000;

export function useApiReady(): ApiState {
  const [state, setState] = useState<ApiState>("checking");

  useEffect(() => {
    const stop = new AbortController();
    const started = Date.now();
    const toWaking = () =>
      setState((current) => (current === "checking" ? "waking" : current));
    const soon = setTimeout(toWaking, SOON_MS);
    const late = setTimeout(() => setState("slow"), SLOW_MS);
    const clear = () => {
      clearTimeout(soon);
      clearTimeout(late);
    };

    async function ask() {
      while (!stop.signal.aborted) {
        const ready = await fetch("/api/ready", { signal: stop.signal }).then(
          (response) => response.ok,
          () => false,
        );
        if (stop.signal.aborted) return;
        if (ready) {
          clear();
          setState((current) => (current === "checking" ? "ready" : "woken"));
          return;
        }
        if (Date.now() - started > GIVE_UP_MS) {
          clear();
          return setState("down");
        }
        toWaking();
        await new Promise((resolve) => setTimeout(resolve, PAUSE_MS));
      }
    }
    void ask();

    return () => {
      stop.abort();
      clear();
    };
  }, []);

  return state;
}
