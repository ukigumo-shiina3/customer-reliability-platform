import Link from "next/link";
import { graphql } from "@/gql";
import { getViewer } from "@/features/shell/viewer";
import { executeAsViewer } from "@/lib/session";
import { updateMemberAccess, updateMemberRole } from "./actions";
import { MemberTable } from "./member-table";

const MembersQuery = graphql(`
  query Members {
    members(includeInactive: true) {
      id
      name
      emailAddress
      role
      active
    }
  }
`);

export async function MemberList() {
  const [{ members }, viewer] = await Promise.all([
    executeAsViewer(MembersQuery, {}),
    getViewer(),
  ]);

  return (
    <>
      <MemberTable
        members={members}
        currentMemberId={viewer.member.id}
        changeAccess={viewer.canManageMembers ? updateMemberAccess : undefined}
        changeRole={viewer.canManageMembers ? updateMemberRole : undefined}
      />
      {viewer.canViewAuditLogs && (
        <Link
          href="/settings/audit"
          className="mt-8 inline-block text-sm text-primary underline underline-offset-4"
        >
          操作の記録を見る
        </Link>
      )}
    </>
  );
}
