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
    "\n  query Customer($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n      externalId\n      planLabel\n      contractStartedOn\n      dataStatus\n      lastReceivedAt\n      settings {\n        label\n        value\n      }\n      onboardingSteps {\n        key\n        label\n        completedAt\n      }\n      featureUsages {\n        key\n        label\n        lastUsedOn\n        daysUsed\n      }\n      usageDays {\n        date\n        coverage\n        loginCount\n        activeUserCount\n      }\n      recentInquiries {\n        id\n        subject\n        status\n        receivedAt\n      }\n      recentTroubles {\n        id\n        occurredAt\n        jobLabel\n        errorClass\n        message\n        requestId\n      }\n    }\n  }\n": typeof types.CustomerDocument,
    "\n  query Customers(\n    $search: String\n    $dataStatus: CustomerDataFilter\n    $sort: CustomerSort\n    $page: Int\n  ) {\n    customers(\n      search: $search\n      dataStatus: $dataStatus\n      sort: $sort\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        name\n        externalId\n        planLabel\n        dataStatus\n        lastLoginOn\n        loginCount\n        previousLoginCount\n        errorCount\n        onboardingDone\n        onboardingTotal\n      }\n    }\n  }\n": typeof types.CustomersDocument,
    "\n  mutation CreateInquiry(\n    $customerId: ID!\n    $subject: String!\n    $category: InquiryCategory!\n    $requesterName: String!\n    $body: String!\n    $requestId: String\n  ) {\n    createInquiry(\n      customerId: $customerId\n      subject: $subject\n      category: $category\n      requesterName: $requesterName\n      body: $body\n      requestId: $requestId\n    ) {\n      id\n    }\n  }\n": typeof types.CreateInquiryDocument,
    "\n  mutation ReplyToInquiry(\n    $inquiryId: ID!\n    $body: String!\n    $internal: Boolean!\n  ) {\n    replyToInquiry(inquiryId: $inquiryId, body: $body, internal: $internal) {\n      id\n    }\n  }\n": typeof types.ReplyToInquiryDocument,
    "\n  mutation OrganizeInquiry(\n    $inquiryId: ID!\n    $assigneeId: ID\n    $category: InquiryCategory!\n  ) {\n    organizeInquiry(\n      inquiryId: $inquiryId\n      assigneeId: $assigneeId\n      category: $category\n    ) {\n      id\n    }\n  }\n": typeof types.OrganizeInquiryDocument,
    "\n  mutation CloseInquiry($inquiryId: ID!, $reason: String!) {\n    closeInquiry(inquiryId: $inquiryId, reason: $reason) {\n      id\n    }\n  }\n": typeof types.CloseInquiryDocument,
    "\n  query CustomerName($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n    }\n  }\n": typeof types.CustomerNameDocument,
    "\n  query Inquiry($id: ID!) {\n    inquiry(id: $id) {\n      id\n      subject\n      category\n      status\n      requesterName\n      requestId\n      receivedAt\n      firstRepliedAt\n      resolvedAt\n      closedAt\n      requesterToken\n      customer {\n        id\n        name\n      }\n      assignee {\n        id\n        name\n      }\n      messages {\n        id\n        authorKind\n        authorName\n        internal\n        body\n        createdAt\n      }\n    }\n    members {\n      id\n      name\n    }\n  }\n": typeof types.InquiryDocument,
    "\n  query Inquiries(\n    $search: String\n    $status: InquiryFilter\n    $category: InquiryCategory\n    $mine: Boolean\n    $page: Int\n  ) {\n    inquiries(\n      search: $search\n      status: $status\n      category: $category\n      mine: $mine\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        subject\n        category\n        status\n        receivedAt\n        firstRepliedAt\n        customer {\n          name\n        }\n        assignee {\n          name\n        }\n      }\n    }\n  }\n": typeof types.InquiriesDocument,
    "\n  mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {\n    updateMemberRole(memberId: $memberId, role: $role) {\n      id\n      role\n    }\n  }\n": typeof types.UpdateMemberRoleDocument,
    "\n  query Members {\n    members {\n      id\n      name\n      emailAddress\n      role\n    }\n  }\n": typeof types.MembersDocument,
    "\n  mutation RequesterReply($token: String!, $body: String!) {\n    requesterReply(token: $token, body: $body) {\n      status\n    }\n  }\n": typeof types.RequesterReplyDocument,
    "\n  mutation RequesterConfirm($token: String!) {\n    requesterConfirm(token: $token) {\n      status\n    }\n  }\n": typeof types.RequesterConfirmDocument,
    "\n  query RequesterInquiry($token: String!) {\n    requesterInquiry(token: $token) {\n      subject\n      status\n      organizationName\n      confirmable\n      messages {\n        id\n        authorKind\n        body\n        createdAt\n      }\n    }\n  }\n": typeof types.RequesterInquiryDocument,
    "\n  query Viewer {\n    viewer {\n      organizationName\n      canManageMembers\n      canHandleInquiries\n      member {\n        id\n        name\n        role\n      }\n    }\n  }\n": typeof types.ViewerDocument,
};
const documents: Documents = {
    "\n  mutation Login($emailAddress: String!, $password: String!) {\n    login(emailAddress: $emailAddress, password: $password) {\n      token\n      expiresAt\n    }\n  }\n": types.LoginDocument,
    "\n  mutation Logout {\n    logout\n  }\n": types.LogoutDocument,
    "\n  query Customer($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n      externalId\n      planLabel\n      contractStartedOn\n      dataStatus\n      lastReceivedAt\n      settings {\n        label\n        value\n      }\n      onboardingSteps {\n        key\n        label\n        completedAt\n      }\n      featureUsages {\n        key\n        label\n        lastUsedOn\n        daysUsed\n      }\n      usageDays {\n        date\n        coverage\n        loginCount\n        activeUserCount\n      }\n      recentInquiries {\n        id\n        subject\n        status\n        receivedAt\n      }\n      recentTroubles {\n        id\n        occurredAt\n        jobLabel\n        errorClass\n        message\n        requestId\n      }\n    }\n  }\n": types.CustomerDocument,
    "\n  query Customers(\n    $search: String\n    $dataStatus: CustomerDataFilter\n    $sort: CustomerSort\n    $page: Int\n  ) {\n    customers(\n      search: $search\n      dataStatus: $dataStatus\n      sort: $sort\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        name\n        externalId\n        planLabel\n        dataStatus\n        lastLoginOn\n        loginCount\n        previousLoginCount\n        errorCount\n        onboardingDone\n        onboardingTotal\n      }\n    }\n  }\n": types.CustomersDocument,
    "\n  mutation CreateInquiry(\n    $customerId: ID!\n    $subject: String!\n    $category: InquiryCategory!\n    $requesterName: String!\n    $body: String!\n    $requestId: String\n  ) {\n    createInquiry(\n      customerId: $customerId\n      subject: $subject\n      category: $category\n      requesterName: $requesterName\n      body: $body\n      requestId: $requestId\n    ) {\n      id\n    }\n  }\n": types.CreateInquiryDocument,
    "\n  mutation ReplyToInquiry(\n    $inquiryId: ID!\n    $body: String!\n    $internal: Boolean!\n  ) {\n    replyToInquiry(inquiryId: $inquiryId, body: $body, internal: $internal) {\n      id\n    }\n  }\n": types.ReplyToInquiryDocument,
    "\n  mutation OrganizeInquiry(\n    $inquiryId: ID!\n    $assigneeId: ID\n    $category: InquiryCategory!\n  ) {\n    organizeInquiry(\n      inquiryId: $inquiryId\n      assigneeId: $assigneeId\n      category: $category\n    ) {\n      id\n    }\n  }\n": types.OrganizeInquiryDocument,
    "\n  mutation CloseInquiry($inquiryId: ID!, $reason: String!) {\n    closeInquiry(inquiryId: $inquiryId, reason: $reason) {\n      id\n    }\n  }\n": types.CloseInquiryDocument,
    "\n  query CustomerName($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n    }\n  }\n": types.CustomerNameDocument,
    "\n  query Inquiry($id: ID!) {\n    inquiry(id: $id) {\n      id\n      subject\n      category\n      status\n      requesterName\n      requestId\n      receivedAt\n      firstRepliedAt\n      resolvedAt\n      closedAt\n      requesterToken\n      customer {\n        id\n        name\n      }\n      assignee {\n        id\n        name\n      }\n      messages {\n        id\n        authorKind\n        authorName\n        internal\n        body\n        createdAt\n      }\n    }\n    members {\n      id\n      name\n    }\n  }\n": types.InquiryDocument,
    "\n  query Inquiries(\n    $search: String\n    $status: InquiryFilter\n    $category: InquiryCategory\n    $mine: Boolean\n    $page: Int\n  ) {\n    inquiries(\n      search: $search\n      status: $status\n      category: $category\n      mine: $mine\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        subject\n        category\n        status\n        receivedAt\n        firstRepliedAt\n        customer {\n          name\n        }\n        assignee {\n          name\n        }\n      }\n    }\n  }\n": types.InquiriesDocument,
    "\n  mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {\n    updateMemberRole(memberId: $memberId, role: $role) {\n      id\n      role\n    }\n  }\n": types.UpdateMemberRoleDocument,
    "\n  query Members {\n    members {\n      id\n      name\n      emailAddress\n      role\n    }\n  }\n": types.MembersDocument,
    "\n  mutation RequesterReply($token: String!, $body: String!) {\n    requesterReply(token: $token, body: $body) {\n      status\n    }\n  }\n": types.RequesterReplyDocument,
    "\n  mutation RequesterConfirm($token: String!) {\n    requesterConfirm(token: $token) {\n      status\n    }\n  }\n": types.RequesterConfirmDocument,
    "\n  query RequesterInquiry($token: String!) {\n    requesterInquiry(token: $token) {\n      subject\n      status\n      organizationName\n      confirmable\n      messages {\n        id\n        authorKind\n        body\n        createdAt\n      }\n    }\n  }\n": types.RequesterInquiryDocument,
    "\n  query Viewer {\n    viewer {\n      organizationName\n      canManageMembers\n      canHandleInquiries\n      member {\n        id\n        name\n        role\n      }\n    }\n  }\n": types.ViewerDocument,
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
export function graphql(source: "\n  query Customer($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n      externalId\n      planLabel\n      contractStartedOn\n      dataStatus\n      lastReceivedAt\n      settings {\n        label\n        value\n      }\n      onboardingSteps {\n        key\n        label\n        completedAt\n      }\n      featureUsages {\n        key\n        label\n        lastUsedOn\n        daysUsed\n      }\n      usageDays {\n        date\n        coverage\n        loginCount\n        activeUserCount\n      }\n      recentInquiries {\n        id\n        subject\n        status\n        receivedAt\n      }\n      recentTroubles {\n        id\n        occurredAt\n        jobLabel\n        errorClass\n        message\n        requestId\n      }\n    }\n  }\n"): typeof import('./graphql').CustomerDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Customers(\n    $search: String\n    $dataStatus: CustomerDataFilter\n    $sort: CustomerSort\n    $page: Int\n  ) {\n    customers(\n      search: $search\n      dataStatus: $dataStatus\n      sort: $sort\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        name\n        externalId\n        planLabel\n        dataStatus\n        lastLoginOn\n        loginCount\n        previousLoginCount\n        errorCount\n        onboardingDone\n        onboardingTotal\n      }\n    }\n  }\n"): typeof import('./graphql').CustomersDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation CreateInquiry(\n    $customerId: ID!\n    $subject: String!\n    $category: InquiryCategory!\n    $requesterName: String!\n    $body: String!\n    $requestId: String\n  ) {\n    createInquiry(\n      customerId: $customerId\n      subject: $subject\n      category: $category\n      requesterName: $requesterName\n      body: $body\n      requestId: $requestId\n    ) {\n      id\n    }\n  }\n"): typeof import('./graphql').CreateInquiryDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation ReplyToInquiry(\n    $inquiryId: ID!\n    $body: String!\n    $internal: Boolean!\n  ) {\n    replyToInquiry(inquiryId: $inquiryId, body: $body, internal: $internal) {\n      id\n    }\n  }\n"): typeof import('./graphql').ReplyToInquiryDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation OrganizeInquiry(\n    $inquiryId: ID!\n    $assigneeId: ID\n    $category: InquiryCategory!\n  ) {\n    organizeInquiry(\n      inquiryId: $inquiryId\n      assigneeId: $assigneeId\n      category: $category\n    ) {\n      id\n    }\n  }\n"): typeof import('./graphql').OrganizeInquiryDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation CloseInquiry($inquiryId: ID!, $reason: String!) {\n    closeInquiry(inquiryId: $inquiryId, reason: $reason) {\n      id\n    }\n  }\n"): typeof import('./graphql').CloseInquiryDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query CustomerName($id: ID!) {\n    customer(id: $id) {\n      id\n      name\n    }\n  }\n"): typeof import('./graphql').CustomerNameDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Inquiry($id: ID!) {\n    inquiry(id: $id) {\n      id\n      subject\n      category\n      status\n      requesterName\n      requestId\n      receivedAt\n      firstRepliedAt\n      resolvedAt\n      closedAt\n      requesterToken\n      customer {\n        id\n        name\n      }\n      assignee {\n        id\n        name\n      }\n      messages {\n        id\n        authorKind\n        authorName\n        internal\n        body\n        createdAt\n      }\n    }\n    members {\n      id\n      name\n    }\n  }\n"): typeof import('./graphql').InquiryDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Inquiries(\n    $search: String\n    $status: InquiryFilter\n    $category: InquiryCategory\n    $mine: Boolean\n    $page: Int\n  ) {\n    inquiries(\n      search: $search\n      status: $status\n      category: $category\n      mine: $mine\n      page: $page\n    ) {\n      totalCount\n      page\n      pageCount\n      nodes {\n        id\n        subject\n        category\n        status\n        receivedAt\n        firstRepliedAt\n        customer {\n          name\n        }\n        assignee {\n          name\n        }\n      }\n    }\n  }\n"): typeof import('./graphql').InquiriesDocument;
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
export function graphql(source: "\n  mutation RequesterReply($token: String!, $body: String!) {\n    requesterReply(token: $token, body: $body) {\n      status\n    }\n  }\n"): typeof import('./graphql').RequesterReplyDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  mutation RequesterConfirm($token: String!) {\n    requesterConfirm(token: $token) {\n      status\n    }\n  }\n"): typeof import('./graphql').RequesterConfirmDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query RequesterInquiry($token: String!) {\n    requesterInquiry(token: $token) {\n      subject\n      status\n      organizationName\n      confirmable\n      messages {\n        id\n        authorKind\n        body\n        createdAt\n      }\n    }\n  }\n"): typeof import('./graphql').RequesterInquiryDocument;
/**
 * The graphql function is used to parse GraphQL queries into a document that can be used by GraphQL clients.
 */
export function graphql(source: "\n  query Viewer {\n    viewer {\n      organizationName\n      canManageMembers\n      canHandleInquiries\n      member {\n        id\n        name\n        role\n      }\n    }\n  }\n"): typeof import('./graphql').ViewerDocument;


export function graphql(source: string) {
  return (documents as any)[source] ?? {};
}
