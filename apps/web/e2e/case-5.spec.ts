import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

// Demo case 5 (docs/demo-scenarios.md): what people ask leads to an improvement, and its effect is measured.

test("an improvement is planned, done, and compared with before", async ({
  page,
}) => {
  await logIn(page, "cs");
  await page.getByRole("link", { name: "改善", exact: true }).click();
  await expect(
    page.getByRole("region", { name: "多い問い合わせ" }),
  ).toContainText("設定方法");

  await page.getByRole("link", { name: "施策を立てる" }).click();
  await page.getByLabel("行うこと").fill("祝日の設定の説明を見直す");
  await page.getByLabel("施策の種類").selectOption("ヘルプページの改善");
  await page.getByLabel("問い合わせの種類").selectOption("設定方法");
  await page.getByLabel("含まれる語").fill("休日");
  await page.getByLabel("期待する効果").fill("問い合わせが減る");
  await page.getByRole("button", { name: "保存する" }).click();
  await expect(
    page.getByRole("heading", { name: "祝日の設定の説明を見直す" }),
  ).toBeVisible();
  await expect(
    page.getByRole("region", { name: "対象の問い合わせ" }),
  ).toContainText("祝日の設定について");

  // One that was done long enough ago to be judged, even though it did not help.
  await page.getByRole("link", { name: "改善", exact: true }).first().click();
  await page.getByRole("link", { name: "よくある操作のFAQを追加した" }).click();
  await expect(page.getByRole("region", { name: "前後の比較" })).toContainText(
    "2件 → 2件",
  );
});
