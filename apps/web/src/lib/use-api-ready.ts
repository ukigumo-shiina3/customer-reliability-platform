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
const SLOW_MS = 70_000;
const PAUSE_MS = 2_000;
const WAKE_AGAIN_MS = 10_000;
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

    // The server holds the request until it is up, so one at a time is enough. The answer is
    // not needed, and cannot be read from another site.
    let asked = false;
    async function wake(url: string) {
      if (asked) return;
      asked = true;
      await fetch(url, { mode: "no-cors", signal: stop.signal }).catch(
        () => undefined,
      );
      setTimeout(() => (asked = false), WAKE_AGAIN_MS);
    }

    async function ask() {
      while (!stop.signal.aborted) {
        const response = await fetch("/api/ready", {
          signal: stop.signal,
        }).catch(() => null);
        const answer = response?.ok
          ? null
          : await response?.json().catch(() => null);
        if (stop.signal.aborted) return;
        if (answer?.wakeUrl) void wake(answer.wakeUrl);
        if (response?.ok) {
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
