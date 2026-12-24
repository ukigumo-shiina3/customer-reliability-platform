import Link from "next/link";
import { Empty } from "@/components/empty";
import { graphql } from "@/gql";
import { formatDateTime } from "@/lib/format";
import { executeAsViewer } from "@/lib/session";

const ErrorGroupsQuery = graphql(`
  query ErrorGroups {
    errorGroups {
      key
      errorClass
      message
      count
      customerCount
      lastAt
    }
  }
`);

export async function ErrorList() {
  const { errorGroups } = await executeAsViewer(ErrorGroupsQuery, {});
  if (errorGroups.length === 0) {
    return <Empty>直近28日間に、エラーの記録はありません。</Empty>;
  }
  return (
    <ul className="divide-y rounded-xl border bg-card">
      {errorGroups.map((group) => (
        <li
          key={group.key}
          className="grid gap-x-6 gap-y-2 p-4 md:grid-cols-[1fr_auto]"
        >
          <div className="min-w-0">
            <Link
              href={`/errors/${group.key}`}
              className="font-medium break-words text-primary underline-offset-4 hover:underline"
            >
              {group.message ?? "詳しい内容は記録されていません"}
            </Link>
            <p className="mt-1 font-mono text-xs break-all text-muted-foreground">
              {group.errorClass}
            </p>
          </div>
          <p className="text-sm md:text-right">
            <span className="font-medium">{group.customerCount}社</span>
            <span className="ml-2">{group.count}回</span>
            <span className="block text-muted-foreground">
              最後は{formatDateTime(group.lastAt)}
            </span>
          </p>
        </li>
      ))}
    </ul>
  );
}
