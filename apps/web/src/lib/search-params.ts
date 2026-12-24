export type SearchParams = Record<string, string | string[] | undefined>;

export function readText(
  value: string | string[] | undefined,
  maxLength = 100,
) {
  return typeof value === "string" ? value.trim().slice(0, maxLength) : "";
}

/** The value if it is one of the options. Anything else in the URL is ignored. */
export function readOption<T extends string>(
  value: string | string[] | undefined,
  options: Record<T, unknown>,
): T | undefined {
  return typeof value === "string" && Object.hasOwn(options, value)
    ? (value as T)
    : undefined;
}

export function readPage(value: string | string[] | undefined) {
  const page = Number(value);
  return Number.isInteger(page) && page > 0 && page < 1_000_000 ? page : 1;
}

/** Builds a link that keeps the current conditions, leaving out the empty ones. */
export function hrefWith(
  path: string,
  params: Record<string, string | number | undefined>,
) {
  const query = new URLSearchParams();
  for (const [name, value] of Object.entries(params)) {
    if (value) query.set(name, String(value));
  }
  return query.size > 0 ? `${path}?${query}` : path;
}
