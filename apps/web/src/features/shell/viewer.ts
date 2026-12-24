import "server-only";
import { cache } from "react";
import { graphql } from "@/gql";
import { executeAsViewer } from "@/lib/session";

const ViewerQuery = graphql(`
  query Viewer {
    viewer {
      organizationName
      canManageMembers
      canHandleInquiries
      canHandleIssues
      canInvestigate
      canWriteArticles
      canRerunJobs
      canViewAuditLogs
      canManageImprovements
      canEraseRecords
      canManageDetection
      member {
        id
        name
        role
      }
    }
  }
`);

/** Deduplicated within one request only. */
export const getViewer = cache(async () => {
  const { viewer } = await executeAsViewer(ViewerQuery, {});
  return viewer;
});
