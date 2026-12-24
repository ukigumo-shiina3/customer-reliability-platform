import { render, screen } from "@testing-library/react";
import { expect, test } from "vitest";
import { MetricValue } from "./metric";

test("tells zero from nothing to measure", () => {
  const { rerender } = render(
    <MetricValue
      label="失敗率"
      metric={{ value: 0 }}
      kind="percent"
      note="5回のうち0回"
    />,
  );
  expect(screen.getByText("0%")).toBeVisible();

  rerender(
    <MetricValue
      label="失敗率"
      metric={{ value: null, excluded: 2 }}
      kind="percent"
      note="0回のうち0回"
    />,
  );
  expect(screen.getByText("データなし")).toBeVisible();
  expect(screen.queryByText("0回のうち0回")).toBeNull();
  expect(screen.getByText("データがない2社を除く")).toBeVisible();
});
