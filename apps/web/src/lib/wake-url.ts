/**
 * Where a visitor's browser can ask the API by itself, as a second way to wake it: the free
 * server does not always wake when the web app's server asks (ADR 0013).
 * Unset where the API has no public address.
 */
export const WAKE_URL = process.env.API_INTERNAL_URL?.startsWith("https://")
  ? new URL("/up", process.env.API_INTERNAL_URL).href
  : null;
