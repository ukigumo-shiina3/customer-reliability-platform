import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

// Demo case 4 (docs/demo-scenarios.md): a failed job is run again safely.

test("support can see that a rerun is safe but not start it", async ({
  page,
}) => {
  await logIn(page, "cs");
  await page.goto("/requests?id=req-hinata-103-closing-2");

  const rerun = page.getByRole("region", { name: /の再実行/ });
  await expect(rerun).toContainText("再実行できます");
  await expect(rerun).toContainText("CREか管理者に依頼してください");
  await expect(rerun.getByRole("button")).toHaveCount(0);
});

test("a failed closing is checked, run again once, and recorded", async ({
  page,
}) => {
  await logIn(page, "admin");

  await page.getByRole("link", { name: "問い合わせ", exact: true }).click();
  await page.getByRole("link", { name: "月次の締めが終わらない" }).click();
  await page.getByRole("link", { name: "req-hinata-103-closing-2" }).click();

  const rerun = page.getByRole("region", { name: /の再実行/ });
  await expect(rerun).toContainText("同じ失敗を再実行して成功しています");
  await rerun.getByLabel("再実行する理由").fill("取り込みの終了を確認した");
  await rerun.getByRole("checkbox").check();
  await rerun.getByRole("button", { name: "再実行する" }).click();

  // The page follows the job by itself.
  await expect(rerun).toContainText("成功しました", { timeout: 20_000 });
  await expect(rerun.getByRole("button")).toHaveCount(0);
  await expect(page.getByRole("region", { name: /最近の実行/ })).toContainText(
    "再実行して成功",
  );

  await page.getByRole("link", { name: "メンバー", exact: true }).click();
  await page.getByRole("link", { name: "操作の記録を見る" }).click();
  await expect(page.getByText("失敗した処理を再実行した")).toBeVisible();
  await expect(page.getByText("再実行が終わった")).toBeVisible();
});
