import Link from "next/link";
import { hrefWith } from "@/lib/search-params";

/** Leads to what happened in the request. */
export function RequestLink({ id }: { id: string }) {
  return (
    <Link
      href={hrefWith("/requests", { id })}
      className="font-mono text-xs break-all text-primary underline-offset-4 hover:underline"
    >
      {id}
    </Link>
  );
}
