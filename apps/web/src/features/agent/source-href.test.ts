import { expect, test } from "vitest";
import { sourceHref } from "./source-href";

test("leads to each kind of record, even when an id holds a colon", () => {
  expect(sourceHref("article:12")).toBe("/articles/12");
  expect(sourceHref("request:a:b&c")).toBe("/requests?id=a%3Ab%26c");
});
