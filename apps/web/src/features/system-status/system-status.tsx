import { connection } from "next/server";
import { graphql } from "@/gql";
import { execute, GraphQLRequestError } from "@/lib/graphql/execute";
import { SystemStatusCard, type SystemStatusState } from "./system-status-card";

const SystemStatusQuery = graphql(`
  query SystemStatus {
    systemStatus {
      databaseConnected
      checkedAt
    }
  }
`);

export async function SystemStatus() {
  await connection();
  return <SystemStatusCard state={await loadState()} />;
}

async function loadState(): Promise<SystemStatusState> {
  try {
    const { systemStatus } = await execute(SystemStatusQuery);
    return { kind: "loaded", ...systemStatus };
  } catch (error) {
    if (!(error instanceof GraphQLRequestError)) throw error;
    console.error("system status:", error.message);
    return { kind: "unreachable" };
  }
}
