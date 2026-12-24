import { defineConfig, devices } from "@playwright/test";

/** Run through bin/e2e, which prepares a database and a build of its own. */
export default defineConfig({
  testDir: "./e2e",
  forbidOnly: Boolean(process.env.CI),
  // The tests share one database and follow a story, so they run in order.
  workers: 1,
  reporter: "list",
  use: {
    ...devices["Desktop Chrome"],
    baseURL: "http://localhost:3100",
    locale: "ja-JP",
    screenshot: "only-on-failure",
  },
  webServer: [
    {
      command: "bin/rails server -p 3101",
      cwd: "../api",
      url: "http://localhost:3101/up",
      env: { PIDFILE: "tmp/pids/e2e.pid" },
    },
    {
      command: "pnpm start --port 3100",
      url: "http://localhost:3100/login",
      env: { API_INTERNAL_URL: "http://localhost:3101" },
    },
  ],
});
