/**
 * Where a visitor's browser can wake the API by itself. The free server was seen to refuse
 * calls from the web app's server while asleep, and then to stay asleep (ADR 0013).
 * Unset where the API has no public address.
 */
export const WAKE_URL = process.env.API_INTERNAL_URL?.startsWith("https://")
  ? new URL("/up", process.env.API_INTERNAL_URL).href
  : null;
