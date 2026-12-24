import { fireEvent, render, screen } from "@testing-library/react";
import { expect, test, vi } from "vitest";
import { ReplyForm } from "./reply-form";

test("makes clear who will read what is written, and sends that choice", async () => {
  const action = vi.fn(async () => ({
    status: "error" as const,
    message: "送れませんでした。",
  }));
  render(<ReplyForm inquiryId="7" action={action} />);
  expect(screen.getByRole("button", { name: "回答を送る" })).toBeVisible();

  fireEvent.click(screen.getByLabelText("社内メモを残す"));
  expect(screen.getByText("相手には見えません。")).toBeVisible();
  fireEvent.change(screen.getByLabelText("社内メモの内容"), {
    target: { value: "調査中" },
  });
  fireEvent.click(screen.getByRole("button", { name: "メモを残す" }));

  expect(await screen.findByRole("alert")).toHaveTextContent("送れません");
  expect(screen.getByLabelText("社内メモの内容")).toHaveValue("調査中");
  const [, form] = action.mock.calls[0] as unknown as [unknown, FormData];
  expect(Object.fromEntries(form)).toEqual({
    inquiryId: "7",
    kind: "note",
    body: "調査中",
  });
});
