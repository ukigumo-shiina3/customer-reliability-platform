const TIME_ZONE = "Asia/Tokyo";

const DATE = new Intl.DateTimeFormat("ja-JP", {
  timeZone: TIME_ZONE,
  year: "numeric",
  month: "numeric",
  day: "numeric",
});

const DATE_TIME = new Intl.DateTimeFormat("ja-JP", {
  timeZone: TIME_ZONE,
  year: "numeric",
  month: "numeric",
  day: "numeric",
  hour: "2-digit",
  minute: "2-digit",
});

const DAY = new Intl.DateTimeFormat("ja-JP", {
  timeZone: TIME_ZONE,
  month: "numeric",
  day: "numeric",
  weekday: "short",
});

/** Accepts a date ("2026-01-31") or a time with an offset. Always shown in Japan time. */
export function formatDate(value: string) {
  return DATE.format(new Date(value));
}

export function formatDateTime(value: string) {
  return DATE_TIME.format(new Date(value));
}

/** For example "1/31(土)". */
export function formatDay(value: string) {
  return DAY.format(new Date(value));
}
