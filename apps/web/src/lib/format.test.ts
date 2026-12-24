import { expect, test } from "vitest";
import { formatDuration, formatPercent } from "./format";

test.each([
  [0.2, "1分未満"],
  [45, "45分"],
  [59.6, "1時間"],
  [200, "3時間20分"],
  [1440, "1日"],
  [3125, "2日4時間"],
])("shows %d minutes as %s", (minutes, text) => {
  expect(formatDuration(minutes)).toBe(text);
});

test.each([
  [0, "0%"],
  [0.01, "0.1%未満"],
  [19.73, "19.7%"],
  [99.99, "99.9%"],
  [100, "100%"],
])("shows %d as %s", (value, text) => {
  expect(formatPercent(value)).toBe(text);
});
