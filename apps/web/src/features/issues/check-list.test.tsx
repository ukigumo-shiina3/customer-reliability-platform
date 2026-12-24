import { render, screen } from "@testing-library/react";
import { expect, test } from "vitest";
import { CheckList } from "./check-list";

test("puts what was found first and names unknown answers as such", () => {
  render(
    <CheckList
      checks={[
        {
          kind: "API_FAILING",
          title: "APIの失敗が多い",
          state: "CLEAR",
          summary: "失敗はありません",
        },
        {
          kind: "NO_RECENT_LOGIN",
          title: "ログインが途絶えている",
          state: "UNKNOWN",
          summary: "データが届いていません",
        },
        {
          kind: "ONBOARDING_STALLED",
          title: "初期設定が終わっていない",
          state: "FOUND",
          summary: "3項目残っています",
        },
      ]}
    />,
  );

  const items = screen.getAllByRole("listitem");
  expect(items[0]).toHaveTextContent("初期設定が終わっていない当てはまる");
  expect(items[1]).toHaveTextContent("ログインが途絶えている判定不能");
  expect(items[2]).toHaveTextContent("APIの失敗が多い当てはまらない");
});
