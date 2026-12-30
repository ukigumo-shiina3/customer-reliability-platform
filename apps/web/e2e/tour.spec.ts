import { expect, test } from "@playwright/test";

test("the videos can be watched without logging in", async ({ page }) => {
  await page.goto("/tour");
  await expect(
    page.getByRole("heading", { name: "動画で見る主な機能" }),
  ).toBeVisible();

  const videos = page.locator("video");
  await expect(videos).toHaveCount(6);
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
