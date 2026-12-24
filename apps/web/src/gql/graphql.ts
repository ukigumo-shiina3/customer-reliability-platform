/* eslint-disable */
import type { DocumentTypeDecoration } from '@graphql-typed-document-node/core';
/** Internal type. DO NOT USE DIRECTLY. */
type Exact<T extends { [key: string]: unknown }> = { [K in keyof T]: T[K] };
/** Internal type. DO NOT USE DIRECTLY. */
export type Incremental<T> = T | { [P in keyof T]?: P extends ' $fragmentName' | '__typename' ? T[P] : never };
export type Coverage =
  /** その日の終わりまで届いている */
  | 'COMPLETE'
  /** データがなく、わからない */
  | 'NONE'
  /** まだ増える可能性がある */
  | 'PARTIAL';

export type CustomerDataFilter =
  /** データが届いている */
  | 'CURRENT'
  /** データが届いておらず、状態を判断できない */
  | 'NOT_CURRENT';

export type CustomerSort =
  /** 最後のログインが古い順 */
  | 'LAST_LOGIN'
  /** 名前順 */
  | 'NAME';

export type DataStatus =
  /** 遅れている */
  | 'DELAYED'
  /** 予定どおり届いている */
  | 'FRESH'
  /** 止まっている */
  | 'STOPPED'
  /** まだ一度も届いていない */
  | 'WAITING';

export type InquiryCategory =
  /** API連携 */
  | 'API'
  /** データ不整合 */
  | 'DATA'
  /** プロダクトの不具合 */
  | 'DEFECT'
  /** ドキュメント不足 */
  | 'DOCUMENTATION'
  /** 操作方法 */
  | 'HOW_TO'
  /** 権限設定 */
  | 'PERMISSION'
  /** 機能要望 */
  | 'REQUEST'
  /** 設定方法 */
  | 'SETUP';

export type InquiryFilter =
  | 'CLOSED'
  | 'IN_PROGRESS'
  | 'OPEN'
  | 'RESOLVED'
  /** 解決も終了もしていない */
  | 'UNFINISHED'
  | 'WAITING';

export type InquiryStatus =
  /** 確認がないまま担当者が終了した */
  | 'CLOSED'
  /** 対応中 */
  | 'IN_PROGRESS'
  /** 未対応 */
  | 'OPEN'
  /** 問い合わせた人が解決を確認した */
  | 'RESOLVED'
  /** 回答済みで、問い合わせた人の確認を待っている */
  | 'WAITING';

export type MemberRole =
  /** 利用者の管理を含むすべての操作 */
  | 'ADMIN'
  /** 技術調査と運用操作を行う担当者 */
  | 'CRE'
  /** カスタマーサポート・カスタマーサクセス */
  | 'CS'
  /** 閲覧のみ */
  | 'VIEWER';

export type MessageAuthor =
  /** 問い合わせた人 */
  | 'REQUESTER'
  /** 担当者 */
  | 'STAFF';

export type LoginMutationVariables = Exact<{
  emailAddress: string;
  password: string;
}>;


export type LoginMutation = { login: { token: string, expiresAt: string } };

export type LogoutMutationVariables = Exact<{ [key: string]: never; }>;


export type LogoutMutation = { logout: boolean };

export type CustomerQueryVariables = Exact<{
  id: string | number;
}>;


export type CustomerQuery = { customer: { id: string, name: string, externalId: string, planLabel: string | null, contractStartedOn: string | null, dataStatus: DataStatus, lastReceivedAt: string | null, settings: Array<{ label: string, value: string }>, onboardingSteps: Array<{ key: string, label: string, completedAt: string | null }>, featureUsages: Array<{ key: string, label: string, lastUsedOn: string | null, daysUsed: number }>, usageDays: Array<{ date: string, coverage: Coverage, loginCount: number | null, activeUserCount: number | null }>, recentInquiries: Array<{ id: string, subject: string, status: InquiryStatus, receivedAt: string }>, recentTroubles: Array<{ id: string, occurredAt: string, jobLabel: string | null, errorClass: string | null, message: string | null, requestId: string | null }> } };

export type CustomersQueryVariables = Exact<{
  search?: string | null | undefined;
  dataStatus?: CustomerDataFilter | null | undefined;
  sort?: CustomerSort | null | undefined;
  page?: number | null | undefined;
}>;


export type CustomersQuery = { customers: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, name: string, externalId: string, planLabel: string | null, dataStatus: DataStatus, lastLoginOn: string | null, loginCount: number, previousLoginCount: number, errorCount: number, onboardingDone: number, onboardingTotal: number }> } };

export type CreateInquiryMutationVariables = Exact<{
  customerId: string | number;
  subject: string;
  category: InquiryCategory;
  requesterName: string;
  body: string;
  requestId?: string | null | undefined;
}>;


export type CreateInquiryMutation = { createInquiry: { id: string } };

export type ReplyToInquiryMutationVariables = Exact<{
  inquiryId: string | number;
  body: string;
  internal: boolean;
}>;


export type ReplyToInquiryMutation = { replyToInquiry: { id: string } };

export type OrganizeInquiryMutationVariables = Exact<{
  inquiryId: string | number;
  assigneeId?: string | number | null | undefined;
  category: InquiryCategory;
}>;


export type OrganizeInquiryMutation = { organizeInquiry: { id: string } };

export type CloseInquiryMutationVariables = Exact<{
  inquiryId: string | number;
  reason: string;
}>;


export type CloseInquiryMutation = { closeInquiry: { id: string } };

export type CustomerNameQueryVariables = Exact<{
  id: string | number;
}>;


export type CustomerNameQuery = { customer: { id: string, name: string } };

export type InquiryQueryVariables = Exact<{
  id: string | number;
}>;


export type InquiryQuery = { inquiry: { id: string, subject: string, category: InquiryCategory, status: InquiryStatus, requesterName: string, requestId: string | null, receivedAt: string, firstRepliedAt: string | null, resolvedAt: string | null, closedAt: string | null, requesterToken: string | null, customer: { id: string, name: string }, assignee: { id: string, name: string } | null, messages: Array<{ id: string, authorKind: MessageAuthor, authorName: string | null, internal: boolean, body: string, createdAt: string }> }, members: Array<{ id: string, name: string }> };

export type InquiriesQueryVariables = Exact<{
  search?: string | null | undefined;
  status?: InquiryFilter | null | undefined;
  category?: InquiryCategory | null | undefined;
  mine?: boolean | null | undefined;
  page?: number | null | undefined;
}>;


export type InquiriesQuery = { inquiries: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, subject: string, category: InquiryCategory, status: InquiryStatus, receivedAt: string, firstRepliedAt: string | null, customer: { name: string }, assignee: { name: string } | null }> } };

export type UpdateMemberRoleMutationVariables = Exact<{
  memberId: string | number;
  role: MemberRole;
}>;


export type UpdateMemberRoleMutation = { updateMemberRole: { id: string, role: MemberRole } };

export type MembersQueryVariables = Exact<{ [key: string]: never; }>;


export type MembersQuery = { members: Array<{ id: string, name: string, emailAddress: string, role: MemberRole }> };

export type RequesterReplyMutationVariables = Exact<{
  token: string;
  body: string;
}>;


export type RequesterReplyMutation = { requesterReply: { status: InquiryStatus } };

export type RequesterConfirmMutationVariables = Exact<{
  token: string;
}>;


export type RequesterConfirmMutation = { requesterConfirm: { status: InquiryStatus } };

export type RequesterInquiryQueryVariables = Exact<{
  token: string;
}>;


export type RequesterInquiryQuery = { requesterInquiry: { subject: string, status: InquiryStatus, organizationName: string, confirmable: boolean, messages: Array<{ id: string, authorKind: MessageAuthor, body: string, createdAt: string }> } };

export type ViewerQueryVariables = Exact<{ [key: string]: never; }>;


export type ViewerQuery = { viewer: { organizationName: string, canManageMembers: boolean, canHandleInquiries: boolean, member: { id: string, name: string, role: MemberRole } } };

export class TypedDocumentString<TResult, TVariables>
  extends String
  implements DocumentTypeDecoration<TResult, TVariables>
{
  __apiType?: NonNullable<DocumentTypeDecoration<TResult, TVariables>['__apiType']>;
  private value: string;
  public __meta__?: Record<string, any> | undefined;

  constructor(value: string, __meta__?: Record<string, any> | undefined) {
    super(value);
    this.value = value;
    this.__meta__ = __meta__;
  }

  override toString(): string & DocumentTypeDecoration<TResult, TVariables> {
    return this.value;
  }
}

export const LoginDocument = new TypedDocumentString(`
    mutation Login($emailAddress: String!, $password: String!) {
  login(emailAddress: $emailAddress, password: $password) {
    token
    expiresAt
  }
}
    `) as unknown as TypedDocumentString<LoginMutation, LoginMutationVariables>;
export const LogoutDocument = new TypedDocumentString(`
    mutation Logout {
  logout
}
    `) as unknown as TypedDocumentString<LogoutMutation, LogoutMutationVariables>;
export const CustomerDocument = new TypedDocumentString(`
    query Customer($id: ID!) {
  customer(id: $id) {
    id
    name
    externalId
    planLabel
    contractStartedOn
    dataStatus
    lastReceivedAt
    settings {
      label
      value
    }
    onboardingSteps {
      key
      label
      completedAt
    }
    featureUsages {
      key
      label
      lastUsedOn
      daysUsed
    }
    usageDays {
      date
      coverage
      loginCount
      activeUserCount
    }
    recentInquiries {
      id
      subject
      status
      receivedAt
    }
    recentTroubles {
      id
      occurredAt
      jobLabel
      errorClass
      message
      requestId
    }
  }
}
    `) as unknown as TypedDocumentString<CustomerQuery, CustomerQueryVariables>;
export const CustomersDocument = new TypedDocumentString(`
    query Customers($search: String, $dataStatus: CustomerDataFilter, $sort: CustomerSort, $page: Int) {
  customers(search: $search, dataStatus: $dataStatus, sort: $sort, page: $page) {
    totalCount
    page
    pageCount
    nodes {
      id
      name
      externalId
      planLabel
      dataStatus
      lastLoginOn
      loginCount
      previousLoginCount
      errorCount
      onboardingDone
      onboardingTotal
    }
  }
}
    `) as unknown as TypedDocumentString<CustomersQuery, CustomersQueryVariables>;
export const CreateInquiryDocument = new TypedDocumentString(`
    mutation CreateInquiry($customerId: ID!, $subject: String!, $category: InquiryCategory!, $requesterName: String!, $body: String!, $requestId: String) {
  createInquiry(
    customerId: $customerId
    subject: $subject
    category: $category
    requesterName: $requesterName
    body: $body
    requestId: $requestId
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<CreateInquiryMutation, CreateInquiryMutationVariables>;
export const ReplyToInquiryDocument = new TypedDocumentString(`
    mutation ReplyToInquiry($inquiryId: ID!, $body: String!, $internal: Boolean!) {
  replyToInquiry(inquiryId: $inquiryId, body: $body, internal: $internal) {
    id
  }
}
    `) as unknown as TypedDocumentString<ReplyToInquiryMutation, ReplyToInquiryMutationVariables>;
export const OrganizeInquiryDocument = new TypedDocumentString(`
    mutation OrganizeInquiry($inquiryId: ID!, $assigneeId: ID, $category: InquiryCategory!) {
  organizeInquiry(
    inquiryId: $inquiryId
    assigneeId: $assigneeId
    category: $category
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<OrganizeInquiryMutation, OrganizeInquiryMutationVariables>;
export const CloseInquiryDocument = new TypedDocumentString(`
    mutation CloseInquiry($inquiryId: ID!, $reason: String!) {
  closeInquiry(inquiryId: $inquiryId, reason: $reason) {
    id
  }
}
    `) as unknown as TypedDocumentString<CloseInquiryMutation, CloseInquiryMutationVariables>;
export const CustomerNameDocument = new TypedDocumentString(`
    query CustomerName($id: ID!) {
  customer(id: $id) {
    id
    name
  }
}
    `) as unknown as TypedDocumentString<CustomerNameQuery, CustomerNameQueryVariables>;
export const InquiryDocument = new TypedDocumentString(`
    query Inquiry($id: ID!) {
  inquiry(id: $id) {
    id
    subject
    category
    status
    requesterName
    requestId
    receivedAt
    firstRepliedAt
    resolvedAt
    closedAt
    requesterToken
    customer {
      id
      name
    }
    assignee {
      id
      name
    }
    messages {
      id
      authorKind
      authorName
      internal
      body
      createdAt
    }
  }
  members {
    id
    name
  }
}
    `) as unknown as TypedDocumentString<InquiryQuery, InquiryQueryVariables>;
export const InquiriesDocument = new TypedDocumentString(`
    query Inquiries($search: String, $status: InquiryFilter, $category: InquiryCategory, $mine: Boolean, $page: Int) {
  inquiries(
    search: $search
    status: $status
    category: $category
    mine: $mine
    page: $page
  ) {
    totalCount
    page
    pageCount
    nodes {
      id
      subject
      category
      status
      receivedAt
      firstRepliedAt
      customer {
        name
      }
      assignee {
        name
      }
    }
  }
}
    `) as unknown as TypedDocumentString<InquiriesQuery, InquiriesQueryVariables>;
export const UpdateMemberRoleDocument = new TypedDocumentString(`
    mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {
  updateMemberRole(memberId: $memberId, role: $role) {
    id
    role
  }
}
    `) as unknown as TypedDocumentString<UpdateMemberRoleMutation, UpdateMemberRoleMutationVariables>;
export const MembersDocument = new TypedDocumentString(`
    query Members {
  members {
    id
    name
    emailAddress
    role
  }
}
    `) as unknown as TypedDocumentString<MembersQuery, MembersQueryVariables>;
export const RequesterReplyDocument = new TypedDocumentString(`
    mutation RequesterReply($token: String!, $body: String!) {
  requesterReply(token: $token, body: $body) {
    status
  }
}
    `) as unknown as TypedDocumentString<RequesterReplyMutation, RequesterReplyMutationVariables>;
export const RequesterConfirmDocument = new TypedDocumentString(`
    mutation RequesterConfirm($token: String!) {
  requesterConfirm(token: $token) {
    status
  }
}
    `) as unknown as TypedDocumentString<RequesterConfirmMutation, RequesterConfirmMutationVariables>;
export const RequesterInquiryDocument = new TypedDocumentString(`
    query RequesterInquiry($token: String!) {
  requesterInquiry(token: $token) {
    subject
    status
    organizationName
    confirmable
    messages {
      id
      authorKind
      body
      createdAt
    }
  }
}
    `) as unknown as TypedDocumentString<RequesterInquiryQuery, RequesterInquiryQueryVariables>;
export const ViewerDocument = new TypedDocumentString(`
    query Viewer {
  viewer {
    organizationName
    canManageMembers
    canHandleInquiries
    member {
      id
      name
      role
    }
  }
}
    `) as unknown as TypedDocumentString<ViewerQuery, ViewerQueryVariables>;