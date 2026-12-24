import Link from "next/link";
import { Empty } from "@/components/empty";
import { Pagination } from "@/components/pagination";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import { formatDate, formatTime } from "@/lib/format";
import { hrefWith, readPage, type SearchParams } from "@/lib/search-params";
import { executeAsViewer } from "@/lib/session";
import { ACTIONS, subjectHref } from "./labels";

const AuditLogsQuery = graphql(`
  query AuditLogs($page: Int) {
    auditLogs(page: $page) {
      totalCount
      page
      pageCount
      nodes {
        id
        action
        memberName
        subjectType
        subjectId
        createdAt
        details {
          label
          value
        }
      }
    }
  }
`);

type Props = { searchParams: Promise<SearchParams> };

export async function AuditLogList({ searchParams }: Props) {
  const { page } = await searchParams;
  const viewer = await getViewer();
  if (!viewer.canViewAuditLogs) {
    return <Empty>操作の記録は、管理者だけが見られます。</Empty>;
  }
  const { auditLogs } = await executeAsViewer(AuditLogsQuery, {
    page: readPage(page),
  });
  if (auditLogs.nodes.length === 0) {
    return <Empty>まだ操作はありません。</Empty>;
  }

  return (
    <>
      <ul className="divide-y rounded-xl border bg-card text-sm">
        {auditLogs.nodes.map((log) => {
          const href = subjectHref(log.subjectType, log.subjectId);
          const action = ACTIONS[log.action] ?? log.action;
          return (
            <li key={log.id} className="p-4 leading-6">
              <p className="text-muted-foreground tabular-nums">
                {formatDate(log.createdAt)} {formatTime(log.createdAt)}
              </p>
              <p>
                <span className="font-medium">
                  {log.memberName ?? "システム"}
                </span>
                <span className="mx-2 text-muted-foreground">／</span>
                {href ? (
                  <Link
                    href={href}
                    className="text-primary underline-offset-4 hover:underline"
                  >
                    {action}
                  </Link>
                ) : (
                  action
                )}
              </p>
              {log.details.length > 0 && (
                <p className="break-words text-muted-foreground">
                  {log.details
                    .map(({ label, value }) => `${label}：${value}`)
                    .join("、")}
                </p>
              )}
            </li>
          );
        })}
      </ul>
      <Pagination
        page={auditLogs.page}
        pageCount={auditLogs.pageCount}
        totalCount={auditLogs.totalCount}
        hrefFor={(page) => hrefWith("/settings/audit", { page })}
      />
    </>
  );
}
