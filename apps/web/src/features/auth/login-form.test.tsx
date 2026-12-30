import { fireEvent, render, screen } from "@testing-library/react";
import { expect, test, vi } from "vitest";
import { FillDemoAccount } from "./fill-demo-account";
import { LoginForm } from "./login-form";

test("submits the entered values and shows why the login failed", async () => {
  const action = vi.fn(async (_previous: unknown, form: FormData) => ({
    status: "error" as const,
    message: `${form.get("emailAddress")} でログインできませんでした。`,
  }));
  render(<LoginForm action={action} />);

  fireEvent.change(screen.getByLabelText("メールアドレス"), {
    target: { value: "cs@example.com" },
  });
  fireEvent.change(screen.getByLabelText("パスワード"), {
    target: { value: "secret" },
  });
  fireEvent.click(screen.getByRole("button", { name: "ログイン" }));

  expect(await screen.findByRole("alert")).toHaveTextContent(
    "cs@example.com でログインできませんでした。",
  );
  expect(screen.getByLabelText("メールアドレス")).toHaveValue("cs@example.com");
  expect(action.mock.calls[0][1].get("password")).toBe("secret");
});

test("logs in with the demo account without typing it", async () => {
  const action = vi.fn(async (_previous: unknown, form: FormData) => ({
    status: "error" as const,
    message: `${form.get("emailAddress")} / ${form.get("password")}`,
  }));
  render(
    <>
      <FillDemoAccount emailAddress="demo@example.com" password="demo" />
      <LoginForm action={action} />
    </>,
  );

  fireEvent.click(
    screen.getByRole("button", { name: "デモ用アカウントを入力する" }),
  );
  fireEvent.click(screen.getByRole("button", { name: "ログイン" }));

  expect(await screen.findByRole("alert")).toHaveTextContent(
    "demo@example.com / demo",
  );
});
