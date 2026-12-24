import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

test("the agent prepares a handover, and a person decides what is sent", async ({
  page,
}) => {
  await logIn(page, "cs");
  await page.getByRole("link", { name: "問い合わせ", exact: true }).click();
  await page.getByRole("link", { name: "従業員のCSVを取り込めない" }).click();

  const agent = page.getByRole("region", { name: "AIの調査" });
  await agent.getByRole("button", { name: "AIに調べてもらう" }).click();
  await expect(agent).toContainText("担当者による対応が必要です", {
    timeout: 20_000,
  });
  await expect(agent).toContainText("これはモックの結果です");
  await expect(
    agent.getByRole("link", { name: "リクエスト req-hinata-102-import-4" }),
  ).toBeVisible();

  await agent.getByLabel("いいえ").check();
  await agent.getByLabel("いちばんの原因").selectOption("ナレッジがない");
  await agent.getByRole("button", { name: "評価を残す" }).click();
  await expect(agent).toContainText("役立たなかった（ナレッジがない）");

  const body = page.getByLabel("回答の内容");
  await expect(body).toHaveValue("");
  await page.getByRole("button", { name: "AIの下書きを入れる" }).click();
  await expect(body).toHaveValue(/担当者が詳しく確認し/);
  await page.getByRole("button", { name: "回答を送る" }).click();
  await expect(page.getByText("担当者が詳しく確認し").first()).toBeVisible();
});
