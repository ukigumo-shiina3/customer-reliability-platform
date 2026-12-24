import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

// Demo case 2 (docs/demo-scenarios.md), the investigation: from the inquiry to the cause.

test("from an inquiry to why the import keeps failing", async ({ page }) => {
  await logIn(page, "cre");

  await page.getByRole("link", { name: "問い合わせ", exact: true }).click();
  await page.getByRole("link", { name: "従業員のCSVを取り込めない" }).click();
  await page.getByRole("link", { name: "req-hinata-102-import-4" }).click();

  const story = page.getByRole("region", { name: "起きたこと" });
  await expect(story.getByRole("listitem")).toHaveCount(3);
  await expect(story).toContainText("ファイルの文字コードShift_JIS");
  await expect(story).toContainText("設定の文字コードUTF-8");

  const runs = page.getByRole("region", { name: /最近の実行/ });
  await expect(runs.getByText("再実行して失敗")).toHaveCount(1);
  await expect(runs.getByText("成功")).toHaveCount(0);
});

test("finds the same error from a piece of its message", async ({ page }) => {
  await logIn(page, "cre");

  await page.getByRole("link", { name: "検索", exact: true }).click();
  await page.getByLabel("探す言葉").fill("文字コードが設定と異なり");
  await page.getByRole("button", { name: "検索" }).click();

  await expect(
    page.getByRole("region", { name: "エラーと失敗した処理（4件）" }),
  ).toContainText("トマリギ人材サービス");
});
