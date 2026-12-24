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

const TIME = new Intl.DateTimeFormat("ja-JP", {
  timeZone: TIME_ZONE,
  hour: "2-digit",
  minute: "2-digit",
  second: "2-digit",
});

const MONTH_DAY = new Intl.DateTimeFormat("ja-JP", {
  timeZone: TIME_ZONE,
  month: "numeric",
  day: "numeric",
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

/** With seconds, for example "09:05:07". */
export function formatTime(value: string) {
  return TIME.format(new Date(value));
}

/** For example "1/31". */
export function formatMonthDay(value: string) {
  return MONTH_DAY.format(new Date(value));
}

/** One decimal at most, without letting a rare failure round to 0% or a gap to 100%. */
export function formatPercent(value: number) {
  if (value > 0 && value < 0.1) return "0.1%未満";
  const rounded = Math.round(value * 10) / 10;
  return `${rounded === 100 && value < 100 ? 99.9 : rounded}%`;
}

/** For example "45分", "3時間20分", "2日4時間". */
export function formatDuration(minutes: number) {
  const total = Math.round(minutes);
  if (total < 1) return "1分未満";
  const [days, hours, rest] = [
    Math.floor(total / 1440),
    Math.floor((total % 1440) / 60),
    total % 60,
  ];
  if (days > 0) return `${days}日${hours > 0 ? `${hours}時間` : ""}`;
  if (hours > 0) return `${hours}時間${rest > 0 ? `${rest}分` : ""}`;
  return `${rest}分`;
}
