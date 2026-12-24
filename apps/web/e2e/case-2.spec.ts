import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

// Demo case 2 (docs/demo-scenarios.md), the investigation: from the inquiry to the cause.

test("from an inquiry to why the import keeps failing", async ({ page }) => {
  await logIn(page, "cre");

  await page.getByRole("link", { name: "問い合わせ", exact: true }).click();
  await page.getByRole("link", { name: "従業員のCSVを取り込めない" }).click();
  await page
    .getByRole("link", { name: "req-hinata-102-import-4", exact: true })
    .click();

  const story = page.getByRole("region", { name: "起きたこと" });
  await expect(story.getByRole("listitem")).toHaveCount(3);
  await expect(story).toContainText("ファイルの文字コードShift_JIS");
  await expect(story).toContainText("設定の文字コードUTF-8");

  const rerun = page.getByRole("region", { name: /の再実行/ });
  await expect(rerun).toContainText("再実行できません");
  await expect(rerun).toContainText("原因を直すまで、再実行しても直りません");
  await expect(rerun.getByRole("button")).toHaveCount(0);

  const runs = page.getByRole("region", { name: /最近の実行/ });
  await expect(runs.getByText("再実行して失敗")).toHaveCount(1);
  await expect(runs.getByText("成功")).toHaveCount(0);
});

test("support hands an investigation to an engineer, who concludes it and writes it up", async ({
  browser,
}) => {
  const support = await (await browser.newContext()).newPage();
  await logIn(support, "cs");
  await support.getByRole("link", { name: "問い合わせ", exact: true }).click();
  await support
    .getByRole("link", { name: "従業員のCSVを取り込めない" })
    .click();
  await support.getByRole("button", { name: "調査を始める" }).click();
  const handover = support.getByRole("region", { name: "ほかの人に引き継ぐ" });
  await handover
    .getByLabel("引き継ぐ相手")
    .selectOption({ label: "伊藤 調査" });
  await handover
    .getByLabel("伝えること")
    .fill("4回失敗しています。原因を調べてください");
  await handover.getByRole("button", { name: "引き継ぐ" }).click();
  await expect(support.getByText("調査中・担当：伊藤 調査")).toBeVisible();

  const engineer = await (await browser.newContext()).newPage();
  await logIn(engineer, "cre");
  await engineer.getByRole("link", { name: "調査", exact: true }).click();
  await engineer
    .getByRole("link", { name: "従業員のCSVを取り込めない" })
    .click();
  const add = engineer.getByRole("region", { name: "記録を足す" });
  await add.getByLabel("内容").fill("設定はUTF-8、ファイルはShift_JIS");
  await add.getByRole("button", { name: "記録する" }).click();
  await expect(
    engineer.getByRole("region", { name: "調査の記録" }),
  ).toContainText("設定はUTF-8、ファイルはShift_JIS");

  const end = engineer.getByRole("region", { name: "結論を出す" });
  await end.getByLabel("原因").fill("ファイルの文字コードが設定と違う");
  await end.getByLabel("行った対応").fill("設定の変更方法を案内した");
  await end.getByRole("button", { name: "調査を終える" }).click();
  await expect(engineer.getByRole("region", { name: "結論" })).toContainText(
    "ファイルの文字コードが設定と違う",
  );

  await engineer.getByRole("link", { name: "ナレッジの記事にする" }).click();
  await expect(engineer.getByLabel("本文")).toHaveValue(
    /ファイルの文字コードが設定と違う/,
  );
  await engineer.getByLabel("公開する").check();
  await engineer.getByRole("button", { name: "保存する" }).click();
  await expect(engineer.getByText("もとになった調査")).toBeVisible();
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
