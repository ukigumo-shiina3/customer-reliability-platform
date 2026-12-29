import { act, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, expect, test, vi } from "vitest";
import { LoadError } from "./load-error";

beforeEach(() => vi.useFakeTimers());
afterEach(() => {
  vi.useRealTimers();
  vi.unstubAllGlobals();
});

function answer(...statuses: number[]) {
  const fetch = vi.fn();
  statuses.forEach((status) =>
    fetch.mockResolvedValueOnce(new Response(null, { status })),
  );
  vi.stubGlobal("fetch", fetch);
}

test("waits for a sleeping server, and loads the page again by itself", async () => {
  answer(503, 204);
  const retry = vi.fn();
  render(<LoadError retry={retry} />);

  await act(() => vi.advanceTimersByTimeAsync(0));
  expect(screen.getByRole("status")).toHaveTextContent("準備中です");
  expect(retry).not.toHaveBeenCalled();

  await act(() => vi.advanceTimersByTimeAsync(2_000));
  expect(retry).toHaveBeenCalledOnce();
});

test("does not try forever when the server is awake but fails", async () => {
  answer(204);
  const retry = vi.fn();
  render(<LoadError retry={retry} />);

  await act(() => vi.advanceTimersByTimeAsync(0));
  expect(screen.getByRole("alert")).toHaveTextContent(
    "情報を取得できませんでした",
  );
  expect(retry).not.toHaveBeenCalled();
});

test("wakes the server from the browser, one request at a time", async () => {
  const wakeUrl = "https://api.example/up";
  const fetch = vi.fn((url: string) =>
    url === wakeUrl
      ? new Promise<Response>(() => {})
      : Promise.resolve(Response.json({ wakeUrl }, { status: 503 })),
  );
  vi.stubGlobal("fetch", fetch);
  render(<LoadError retry={vi.fn()} />);

  await act(() => vi.advanceTimersByTimeAsync(5_000));
  const urls = fetch.mock.calls.map(([url]) => url);
  expect(urls.filter((url) => url === "/api/ready").length).toBeGreaterThan(1);
  expect(urls.filter((url) => url === wakeUrl)).toHaveLength(1);
});
