import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

test("one customer's failure leads to another who has not asked", async ({
  page,
}) => {
  await logIn(page, "cre");

  await page.getByRole("link", { name: "顧客", exact: true }).click();
  await page.getByRole("link", { name: "カザグルマ警備" }).click();
  await page
    .getByRole("region", { name: "最近のエラーと失敗した処理" })
    .getByRole("link")
    .first()
    .click();
  await page
    .getByRole("link", { name: "同じエラーの影響を受けた顧客" })
    .click();

  const affected = page.getByRole("region", {
    name: "影響を受けた顧客（2社）",
  });
  const first = affected.locator("> div > ul > li").first();
  await expect(first).toContainText("スズナリ文具");
  await expect(first).toContainText("発生してから問い合わせなし");
});
