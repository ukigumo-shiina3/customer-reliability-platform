import { expect, test } from "@playwright/test";
import { logIn } from "./log-in";

test("the videos can be watched without logging in", async ({ page }) => {
  await page.goto("/tour");
  await expect(
    page.getByRole("heading", { name: "動画で見る主な機能" }),
  ).toBeVisible();

  const videos = page.locator("video");
  await expect(videos).toHaveCount(9);
  for (const video of await videos.all()) {
    for (const url of [
      await video.getAttribute("poster"),
      await video.locator("source").getAttribute("src"),
    ]) {
      const response = await page.request.get(url!, { maxRedirects: 0 });
      expect(response.status(), url!).toBe(200);
    }
  }
});

test("the guide explains every item of the menu", async ({ page }) => {
  await page.goto("/guide");
  const guide = page.getByRole("article");
  const titles = await guide.getByRole("heading").allTextContents();
  for (const image of await guide.getByRole("img").all()) {
    const url = await image.getAttribute("src");
    const response = await page.request.get(url!, { maxRedirects: 0 });
    expect(response.status(), url!).toBe(200);
  }

  await logIn(page, "viewer");
  const menu = page.getByRole("navigation", { name: "メインメニュー" });
  const items = await menu.getByRole("link").allTextContents();
  expect(titles.toSorted()).toEqual(items.toSorted());
});
