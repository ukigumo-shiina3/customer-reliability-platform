import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

test("a stopped member can no longer log in, until allowed again", async ({
  page,
  browser,
}) => {
  await logIn(page, "admin");
  await page.getByRole("link", { name: "メンバー" }).click();
  await page
    .getByRole("button", { name: "江口 閲覧さんの利用を止める" })
    .click();
  const allow = page.getByRole("button", {
    name: "江口 閲覧さんの利用を再開する",
  });
  await expect(allow).toBeVisible();

  const other = await (await browser.newContext()).newPage();
  await other.goto("/login");
  await other.getByLabel("メールアドレス").fill("viewer@hinata.example");
  await other.getByLabel("パスワード").fill("demo-password-1234");
  await other.getByRole("button", { name: "ログイン" }).click();
  await expect(other.getByText("ログインできませんでした")).toBeVisible();

  await allow.click();
  await expect(allow).toBeHidden();
});

test("an admin removes what should not have been written", async ({ page }) => {
  await logIn(page, "admin");
  const response = await page.goto("/inquiries");
  expect(response?.headers()["content-security-policy"]).toContain(
    "frame-ancestors 'none'",
  );
  await page.getByRole("link", { name: "祝日の設定について" }).first().click();
  const first = page
    .getByRole("listitem")
    .filter({ hasText: "内容を削除する" });
  await first.first().getByText("内容を削除する").click();
  await first
    .first()
    .getByRole("button", { name: "元に戻せないことを確認して削除する" })
    .click();
  await expect(first.first()).toContainText("（この内容は削除しました）");
});
