import { hrefWith } from "@/lib/search-params";

/** The key is a kind and an id, for example "article:1". */
export function sourceHref(key: string) {
  const separator = key.indexOf(":");
  const [kind, id] = [key.slice(0, separator), key.slice(separator + 1)];
  if (kind === "request") return hrefWith("/requests", { id });
  const paths: Record<string, string> = {
    article: "/articles",
    inquiry: "/inquiries",
    customer: "/customers",
  };
  return `${paths[kind]}/${id}`;
}
