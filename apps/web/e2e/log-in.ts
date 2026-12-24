import { expect, type Page } from "@playwright/test";

export async function logIn(page: Page, name: string) {
  await page.goto("/login");
  await page.getByLabel("メールアドレス").fill(`${name}@hinata.example`);
  await page.getByLabel("パスワード").fill("demo-password-1234");
  await page.getByRole("button", { name: "ログイン" }).click();
  await expect(page.getByRole("heading", { name: "ホーム" })).toBeVisible();
}
