import { expect, type Page, test } from "@playwright/test";

// Demo case 1 (docs/demo-scenarios.md): support notices a customer who is stuck, sees why,
// and records what was done.

const CUSTOMER = "コモレビ雑貨店";

async function logIn(page: Page, name: string) {
  await page.goto("/login");
  await page.getByLabel("メールアドレス").fill(`${name}@hinata.example`);
  await page.getByLabel("パスワード").fill("demo-password-1234");
  await page.getByRole("button", { name: "ログイン" }).click();
  await expect(page.getByRole("heading", { name: "ホーム" })).toBeVisible();
}

test("from the dashboard to a finished issue", async ({ page }) => {
  await logIn(page, "cs");

  await page.getByRole("link", { name: "支援が必要な顧客" }).click();
  const row = page.getByRole("row", { name: CUSTOMER });
  await expect(row).toContainText("初期設定が終わっていない");
  await expect(row).toContainText("利用が減っている");
  await expect(page.getByRole("row", { name: "ソラミミ商会" })).toHaveCount(0);

  await row.getByRole("link", { name: CUSTOMER }).click();
  await expect(
    page.getByRole("region", { name: "初期設定の進み具合" }),
  ).toContainText("5項目のうち2項目が完了");
  await page
    .getByRole("region", { name: "対応が必要な課題" })
    .getByRole("link", { name: "初期設定が終わっていない" })
    .click();

  await expect(
    page.getByRole("region", { name: "支援が必要と判断した理由" }),
  ).toContainText("勤務ルールの設定");

  const handling = page.getByRole("region", { name: "対応", exact: true });
  await handling.getByLabel("担当者").selectOption({ label: "上田 支援" });
  await handling.getByRole("radio", { name: "対応中" }).check();
  await handling.getByRole("button", { name: "保存する" }).click();
  await expect(handling.getByRole("status")).toHaveText("保存しました");

  await handling.getByRole("radio", { name: "対応済み" }).check();
  await handling
    .getByLabel("対応の結果")
    .fill("電話で勤務ルールの設定を案内し、完了を確認した");
  await handling.getByRole("button", { name: "保存する" }).click();
  await expect(page.getByText("対応の終了")).toBeVisible();

  await page.getByRole("link", { name: "課題", exact: true }).click();
  const issues = page.getByRole("main").getByRole("listitem");
  await expect(issues.filter({ hasText: CUSTOMER }).first()).toBeVisible();
  await expect(
    issues.filter({ hasText: "初期設定が終わっていない" }),
  ).toHaveCount(0);
});

test("a customer whose data has stopped is not called a problem or healthy", async ({
  page,
}) => {
  await logIn(page, "cs");

  await page.getByRole("link", { name: "状態がわからない顧客" }).click();
  await page.getByRole("link", { name: "オボロヅキ製薬" }).click();

  await expect(page.getByRole("note")).toContainText("判断できません");
  await expect(
    page.getByRole("listitem").filter({ hasText: "ログインが途絶えている" }),
  ).toContainText("判定不能");
  await expect(
    page.getByRole("region", { name: "対応が必要な課題" }),
  ).toHaveCount(0);
});

test("a viewer can read an issue but not handle it", async ({ page }) => {
  await logIn(page, "viewer");

  await page.getByRole("link", { name: "課題", exact: true }).click();
  await page.getByRole("link", { name: "APIの失敗が多い" }).click();

  await expect(
    page.getByRole("region", { name: "支援が必要と判断した理由" }),
  ).toBeVisible();
  await expect(page.getByRole("button", { name: "保存する" })).toHaveCount(0);
});
