import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

test("an inquiry shows what solved the same trouble before", async ({
  page,
}) => {
  await logIn(page, "cs");

  await page.getByRole("link", { name: "問い合わせ", exact: true }).click();
  await page.getByRole("link", { name: "月次の締めが終わらない" }).click();

  const related = page.getByRole("region", { name: "参考になりそうな記録" });
  await expect(
    related.getByRole("link", {
      name: "月次の締め処理が時間切れで失敗した",
      exact: true,
    }),
  ).toBeVisible();
  await related
    .getByRole("link", { name: "月次の締め処理が時間切れで失敗したとき" })
    .click();
  await expect(page.getByRole("article")).toContainText("社内だけで使う");
});
