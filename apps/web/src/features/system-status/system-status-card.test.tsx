import { render, screen } from "@testing-library/react";
import { expect, test } from "vitest";
import { SystemStatusCard } from "./system-status-card";

function statusOf(label: string) {
  return screen.getByText(label).nextElementSibling;
}

test("shows both as healthy, with the check time in Japan time", () => {
  render(
    <SystemStatusCard
      state={{
        kind: "loaded",
        databaseConnected: true,
        checkedAt: "2026-01-01T00:00:00Z",
      }}
    />,
  );
  expect(statusOf("API")).toHaveTextContent("正常");
  expect(statusOf("データベース")).toHaveTextContent("正常");
  expect(screen.getByText("2026/1/1 9:00:00")).toBeInTheDocument();
});

test("separates a database failure from an API failure", () => {
  render(
    <SystemStatusCard
      state={{
        kind: "loaded",
        databaseConnected: false,
        checkedAt: "2026-01-01T00:00:00Z",
      }}
    />,
  );
  expect(statusOf("API")).toHaveTextContent("正常");
  expect(statusOf("データベース")).toHaveTextContent("接続できません");
});

test("does not guess the database state when the API is unreachable", () => {
  render(<SystemStatusCard state={{ kind: "unreachable" }} />);
  expect(statusOf("データベース")).toHaveTextContent("判定不能");
  expect(screen.getByRole("alert")).toHaveTextContent("APIに接続できません");
});
