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

export type MemberRole =
  /** 利用者の管理を含むすべての操作 */
  | 'ADMIN'
  /** 技術調査と運用操作を行う担当者 */
  | 'CRE'
  /** カスタマーサポート・カスタマーサクセス */
  | 'CS'
  /** 閲覧のみ */
  | 'VIEWER';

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


export type CustomerQuery = { customer: { id: string, name: string, externalId: string, planLabel: string | null, contractStartedOn: string | null, dataStatus: DataStatus, lastReceivedAt: string | null, settings: Array<{ label: string, value: string }>, onboardingSteps: Array<{ key: string, label: string, completedAt: string | null }>, featureUsages: Array<{ key: string, label: string, lastUsedOn: string | null, daysUsed: number }>, usageDays: Array<{ date: string, coverage: Coverage, loginCount: number | null, activeUserCount: number | null }>, recentTroubles: Array<{ id: string, occurredAt: string, jobLabel: string | null, errorClass: string | null, message: string | null, requestId: string | null }> } };

export type CustomersQueryVariables = Exact<{
  search?: string | null | undefined;
  dataStatus?: CustomerDataFilter | null | undefined;
  sort?: CustomerSort | null | undefined;
  page?: number | null | undefined;
}>;


export type CustomersQuery = { customers: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, name: string, externalId: string, planLabel: string | null, dataStatus: DataStatus, lastLoginOn: string | null, loginCount: number, previousLoginCount: number, errorCount: number, onboardingDone: number, onboardingTotal: number }> } };

export type UpdateMemberRoleMutationVariables = Exact<{
  memberId: string | number;
  role: MemberRole;
}>;


export type UpdateMemberRoleMutation = { updateMemberRole: { id: string, role: MemberRole } };

export type MembersQueryVariables = Exact<{ [key: string]: never; }>;


export type MembersQuery = { members: Array<{ id: string, name: string, emailAddress: string, role: MemberRole }> };

export type ViewerQueryVariables = Exact<{ [key: string]: never; }>;


export type ViewerQuery = { viewer: { organizationName: string, canManageMembers: boolean, member: { id: string, name: string, role: MemberRole } } };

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
export const ViewerDocument = new TypedDocumentString(`
    query Viewer {
  viewer {
    organizationName
    canManageMembers
    member {
      id
      name
      role
    }
  }
}
    `) as unknown as TypedDocumentString<ViewerQuery, ViewerQueryVariables>;