/* eslint-disable */
import * as types from './graphql';



/**
 * Map of all GraphQL operations in the project.
 *
 * This map has several performance disadvantages:
 * 1. It is not tree-shakeable, so it will include all operations in the project.
 * 2. It is not minifiable, so the string of a GraphQL query will be multiple times inside the bundle.
 * 3. It does not support dead code elimination, so it will add unused operations.
 *
 * Therefore it is highly recommended to use the babel or swc plugin for production.
 * Learn more about it here: https://the-guild.dev/graphql/codegen/plugins/presets/preset-client#reducing-bundle-size
 */
type Documents = {
    "\n  mutation Login($emailAddress: String!, $password: String!) {\n    login(emailAddress: $emailAddress, password: $password) {\n      token\n      expiresAt\n    }\n  }\n": typeof types.LoginDocument,
    "\n  mutation Logout {\n    logout\n  }\n": typeof types.LogoutDocument,
    "\n  query Customer($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n      externalId\n      planLabel\n      contractStartedOn\n      dataStatus\n      lastReceivedAt\n      settings {\n        label\n        value\n      }\n      onboardingSteps {\n        key\n        label\n        completedAt\n      }\n      featureUsages {\n        key\n        label\n        lastUsedOn\n        daysUsed\n      }\n      usageDays {\n        date\n        coverage\n        loginCount\n        activeUserCount\n      }\n      recentTroubles {\n        id\n        occurredAt\n        jobLabel\n        errorClass\n        message\n        requestId\n      }\n    }\n  }\n": typeof types.CustomerDocument,
    "\n  query Customers(\n    $search: String\n    $dataStatus: CustomerDataFilter\n    $sort: CustomerSort\n    $page: Int\n  ) {\n    customers(\n      search: $search\n      dataStatus: $dataStatus\n      sort: $sort\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        name\n        externalId\n        planLabel\n        dataStatus\n        lastLoginOn\n        loginCount\n        previousLoginCount\n        errorCount\n        onboardingDone\n        onboardingTotal\n      }\n    }\n  }\n": typeof types.CustomersDocument,
    "\n  mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {\n    updateMemberRole(memberId: $memberId, role: $role) {\n      id\n      role\n    }\n  }\n": typeof types.UpdateMemberRoleDocument,
    "\n  query Members {\n    members {\n      id\n      name\n      emailAddress\n      role\n    }\n  }\n": typeof types.MembersDocument,
    "\n  query Viewer {\n    viewer {\n      organizationName\n      canManageMembers\n      member {\n        id\n        name\n        role\n      }\n    }\n  }\n": typeof types.ViewerDocument,
};
const documents: Documents = {
    "\n  mutation Login($emailAddress: String!, $password: String!) {\n    login(emailAddress: $emailAddress, password: $password) {\n      token\n      expiresAt\n    }\n  }\n": types.LoginDocument,
    "\n  mutation Logout {\n    logout\n  }\n": types.LogoutDocument,
    "\n  query Customer($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n      externalId\n      planLabel\n      contractStartedOn\n      dataStatus\n      lastReceivedAt\n      settings {\n        label\n        value\n      }\n      onboardingSteps {\n        key\n        label\n        completedAt\n      }\n      featureUsages {\n        key\n        label\n        lastUsedOn\n        daysUsed\n      }\n      usageDays {\n        date\n        coverage\n        loginCount\n        activeUserCount\n      }\n      recentTroubles {\n        id\n        occurredAt\n        jobLabel\n        errorClass\n        message\n        requestId\n      }\n    }\n  }\n": types.CustomerDocument,
    "\n  query Customers(\n    $search: String\n    $dataStatus: CustomerDataFilter\n    $sort: CustomerSort\n    $page: Int\n  ) {\n    customers(\n      search: $search\n      dataStatus: $dataStatus\n      sort: $sort\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        name\n        externalId\n        planLabel\n        dataStatus\n        lastLoginOn\n        loginCount\n        previousLoginCount\n        errorCount\n        onboardingDone\n        onboardingTotal\n      }\n    }\n  }\n": types.CustomersDocument,
    "\n  mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {\n    updateMemberRole(memberId: $memberId, role: $role) {\n      id\n      role\n    }\n  }\n": types.UpdateMemberRoleDocument,
    "\n  query Members {\n    members {\n      id\n      name\n      emailAddress\n      role\n    }\n  }\n": types.MembersDocument,
    "\n  query Viewer {\n    viewer {\n      organizationName\n      canManageMembers\n      member {\n        id\n        name\n        role\n      }\n    }\n  }\n": types.ViewerDocument,
};

/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation Login($emailAddress: String!, $password: String!) {\n    login(emailAddress: $emailAddress, password: $password) {\n      token\n      expiresAt\n    }\n  }\n"): typeof import('./graphql').LoginDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation Logout {\n    logout\n  }\n"): typeof import('./graphql').LogoutDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Customer($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n      externalId\n      planLabel\n      contractStartedOn\n      dataStatus\n      lastReceivedAt\n      settings {\n        label\n        value\n      }\n      onboardingSteps {\n        key\n        label\n        completedAt\n      }\n      featureUsages {\n        key\n        label\n        lastUsedOn\n        daysUsed\n      }\n      usageDays {\n        date\n        coverage\n        loginCount\n        activeUserCount\n      }\n      recentTroubles {\n        id\n        occurredAt\n        jobLabel\n        errorClass\n        message\n        requestId\n      }\n    }\n  }\n"): typeof import('./graphql').CustomerDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Customers(\n    $search: String\n    $dataStatus: CustomerDataFilter\n    $sort: CustomerSort\n    $page: Int\n  ) {\n    customers(\n      search: $search\n      dataStatus: $dataStatus\n      sort: $sort\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        name\n        externalId\n        planLabel\n        dataStatus\n        lastLoginOn\n        loginCount\n        previousLoginCount\n        errorCount\n        onboardingDone\n        onboardingTotal\n      }\n    }\n  }\n"): typeof import('./graphql').CustomersDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {\n    updateMemberRole(memberId: $memberId, role: $role) {\n      id\n      role\n    }\n  }\n"): typeof import('./graphql').UpdateMemberRoleDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Members {\n    members {\n      id\n      name\n      emailAddress\n      role\n    }\n  }\n"): typeof import('./graphql').MembersDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Viewer {\n    viewer {\n      organizationName\n      canManageMembers\n      member {\n        id\n        name\n        role\n      }\n    }\n  }\n"): typeof import('./graphql').ViewerDocument;


export function graphql(source: string) {
  return (documents as any)[source] ?? {};
}
