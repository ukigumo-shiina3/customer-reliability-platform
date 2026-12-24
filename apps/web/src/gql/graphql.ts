/* eslint-disable */
import type { DocumentTypeDecoration } from '@graphql-typed-document-node/core';
/** Internal type. DO NOT USE DIRECTLY. */
type Exact<T extends { [key: string]: unknown }> = { [K in keyof T]: T[K] };
/** Internal type. DO NOT USE DIRECTLY. */
export type Incremental<T> = T | { [P in keyof T]?: P extends ' $fragmentName' | '__typename' ? T[P] : never };
export type AgentAction =
  /** 答える */
  | 'ANSWER'
  /** 聞き返す */
  | 'ASK'
  /** 担当者が対応する */
  | 'HAND_OVER';

export type AgentRunStatus =
  /** 終わった */
  | 'DONE'
  /** 途中で止まった */
  | 'FAILED'
  /** 調べている */
  | 'RUNNING';

export type ArticleAudience =
  /** 顧客に伝えてよい */
  | 'CUSTOMER'
  /** 社内だけで使う */
  | 'INTERNAL';

export type CheckState =
  /** 当てはまらない */
  | 'CLEAR'
  /** 当てはまる */
  | 'FOUND'
  /** データが足りず、判定できない */
  | 'UNKNOWN';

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

export type ImprovementKind =
  /** 監視・通知の追加 */
  | 'ALERT'
  /** 定型業務の自動化 */
  | 'AUTOMATION'
  /** FAQの追加 */
  | 'FAQ'
  /** 機能の改善 */
  | 'FEATURE'
  /** ヘルプページの改善 */
  | 'HELP_PAGE'
  /** AIの指示文の改善 */
  | 'PROMPT'
  /** 検索の改善 */
  | 'SEARCH'
  /** 画面の改善 */
  | 'UI';

export type ImprovementPriority =
  /** 高 */
  | 'HIGH'
  /** 低 */
  | 'LOW'
  /** 中 */
  | 'MEDIUM';

export type ImprovementStatus =
  /** 実施済み */
  | 'DONE'
  /** 取りやめ */
  | 'DROPPED'
  /** 進行中 */
  | 'IN_PROGRESS'
  /** 予定 */
  | 'PLANNED';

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

export type InvestigationEntryKind =
  /** 確認した方法と結果 */
  | 'CHECK'
  /** 結論 */
  | 'CONCLUSION'
  /** わかった事実 */
  | 'FACT'
  /** 引き継ぎ */
  | 'HANDOVER'
  /** まだ確かめていない仮説 */
  | 'HYPOTHESIS'
  /** 再開 */
  | 'REOPENING';

export type IssueFilter =
  | 'CLEARED'
  | 'DISMISSED'
  | 'DONE'
  | 'IN_PROGRESS'
  | 'OPEN'
  /** 未対応または対応中 */
  | 'UNFINISHED';

/** 担当者が選べる状況 */
export type IssueHandlingStatus =
  /** 対応不要 */
  | 'DISMISSED'
  /** 対応済み */
  | 'DONE'
  /** 対応中 */
  | 'IN_PROGRESS'
  /** 未対応 */
  | 'OPEN';

export type IssueKind =
  /** APIの失敗が多い */
  | 'API_FAILING'
  /** 処理が失敗したままになっている */
  | 'BATCH_FAILING'
  /** ログインが途絶えている */
  | 'NO_RECENT_LOGIN'
  /** 初期設定が終わっていない */
  | 'ONBOARDING_STALLED'
  /** 同じ種類の問い合わせが続いている */
  | 'REPEATED_INQUIRIES'
  /** 問い合わせが長く解決していない */
  | 'UNRESOLVED_INQUIRY'
  /** 利用が減っている */
  | 'USAGE_DECLINING';

export type IssueStatus =
  /** 対応する前に、条件に当てはまらなくなった */
  | 'CLEARED'
  /** 対応不要と判断した */
  | 'DISMISSED'
  /** 対応済み */
  | 'DONE'
  /** 対応中 */
  | 'IN_PROGRESS'
  /** 未対応 */
  | 'OPEN';

export type JobRerunStatus =
  /** 失敗 */
  | 'FAILED'
  /** 受け付けた */
  | 'REQUESTED'
  /** 実行中 */
  | 'RUNNING'
  /** 成功 */
  | 'SUCCEEDED'
  /** 結果を確認できなかった。実行された可能性がある */
  | 'UNKNOWN';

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

export type RecordableEntryKind =
  /** 確認したこと */
  | 'CHECK'
  /** 事実 */
  | 'FACT'
  /** 仮説 */
  | 'HYPOTHESIS';

export type UnhelpfulCause =
  /** 顧客の情報が足りない */
  | 'CUSTOMER_DATA'
  /** 人による対応が必要 */
  | 'HUMAN_NEEDED'
  /** 問い合わせの内容が足りない */
  | 'INQUIRY'
  /** AIの判断が間違っている */
  | 'JUDGEMENT'
  /** ナレッジがない */
  | 'KNOWLEDGE'
  /** 記録はあるのに見つけていない */
  | 'SEARCH';

export type StartAgentRunMutationVariables = Exact<{
  inquiryId: string | number;
}>;


export type StartAgentRunMutation = { startAgentRun: { id: string } };

export type RateAgentRunMutationVariables = Exact<{
  runId: string | number;
  helpful: boolean;
  cause?: UnhelpfulCause | null | undefined;
}>;


export type RateAgentRunMutation = { rateAgentRun: { id: string } };

export type AiReportQueryVariables = Exact<{
  split?: string | null | undefined;
}>;


export type AiReportQuery = { aiReport: { totalCases: number, runsToday: number, runsPerDay: number, usage: Array<{ model: string, runs: number, modelCalls: number, inputTokens: number, outputTokens: number, troubled: number, paidTierDollars: number | null }>, versions: Array<{ model: string, promptVersion: string, measuredAt: string, measured: number, passed: number, actionPassed: number, sourcesPassed: number, mentionsPassed: number, forbidden: number, answeredInsteadOfHandingOver: number, averageSeconds: number, averageTokens: number, outcomes: Array<{ caseId: string, subject: string, why: string, expected: AgentAction, action: AgentAction, actionPassed: boolean, sourcesPassed: boolean, mentionsPassed: boolean, forbidden: Array<string>, passed: boolean, problem: string | null, reply: string | null }> }> } };

export type SaveArticleMutationVariables = Exact<{
  articleId?: string | number | null | undefined;
  investigationId?: string | number | null | undefined;
  title: string;
  body: string;
  category: InquiryCategory;
  audience: ArticleAudience;
  published: boolean;
}>;


export type SaveArticleMutation = { saveArticle: { id: string } };

export type ArticlesQueryVariables = Exact<{
  search?: string | null | undefined;
  category?: InquiryCategory | null | undefined;
  page?: number | null | undefined;
}>;


export type ArticlesQuery = { articles: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, title: string, category: InquiryCategory, audience: ArticleAudience, publishedAt: string | null, updatedAt: string }> } };

export type ArticleQueryVariables = Exact<{
  id: string | number;
}>;


export type ArticleQuery = { article: { id: string, title: string, body: string, category: InquiryCategory, audience: ArticleAudience, publishedAt: string | null, updatedAt: string, author: { name: string }, investigation: { id: string, title: string } | null } };

export type ArticleSourceQueryVariables = Exact<{
  id: string | number;
}>;


export type ArticleSourceQuery = { investigation: { id: string, title: string, cause: string | null, remedy: string | null, inquiry: { category: InquiryCategory } | null } };

export type AuditLogsQueryVariables = Exact<{
  page?: number | null | undefined;
}>;


export type AuditLogsQuery = { auditLogs: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, action: string, memberName: string | null, subjectType: string | null, subjectId: string | null, createdAt: string, details: Array<{ label: string, value: string }> }> } };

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


export type CustomerQuery = { customer: { id: string, name: string, externalId: string, planLabel: string | null, contractStartedOn: string | null, dataStatus: DataStatus, lastReceivedAt: string | null, checks: Array<{ kind: IssueKind, title: string, state: CheckState, summary: string }>, openIssues: Array<{ id: string, title: string, status: IssueStatus, summary: string, assignee: { name: string } | null }>, settings: Array<{ label: string, value: string }>, onboardingSteps: Array<{ key: string, label: string, completedAt: string | null }>, featureUsages: Array<{ key: string, label: string, lastUsedOn: string | null, daysUsed: number }>, usageDays: Array<{ date: string, coverage: Coverage, loginCount: number | null, activeUserCount: number | null }>, recentInquiries: Array<{ id: string, subject: string, status: InquiryStatus, receivedAt: string }>, recentTroubles: Array<{ id: string, occurredAt: string, jobLabel: string | null, errorClass: string | null, message: string | null, requestId: string | null }> } };

export type CustomersQueryVariables = Exact<{
  search?: string | null | undefined;
  dataStatus?: CustomerDataFilter | null | undefined;
  needsSupport?: boolean | null | undefined;
  sort?: CustomerSort | null | undefined;
  page?: number | null | undefined;
}>;


export type CustomersQuery = { customers: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, name: string, externalId: string, planLabel: string | null, dataStatus: DataStatus, lastLoginOn: string | null, loginCount: number, previousLoginCount: number, errorCount: number, onboardingDone: number, onboardingTotal: number, issues: Array<{ id: string, title: string }> }> } };

export type DashboardQueryVariables = Exact<{ [key: string]: never; }>;


export type DashboardQuery = { dashboard: { customerCount: number, customersWithoutData: number, customersNeedingSupport: number, unassignedIssues: number, unfinishedInquiries: number, unansweredInquiries: number, firstReplyTime: { value: number | null, total: number }, resolutionTime: { value: number | null, total: number }, resolutionRate: { value: number | null, count: number | null, total: number, excluded: number }, onboardingRate: { value: number | null, count: number | null, total: number, excluded: number }, apiErrorRate: { value: number | null, count: number | null, total: number, excluded: number }, batchFailureRate: { value: number | null, count: number | null, total: number, excluded: number }, categories: Array<{ category: InquiryCategory, count: number, resolutionRate: { value: number | null, count: number | null, total: number, excluded: number } }>, weeklyInquiries: Array<{ startsOn: string, endsOn: string, count: number }>, features: Array<{ key: string, label: string, rate: { value: number | null, count: number | null, total: number, excluded: number } }> } };

export type ChangeDetectionThresholdsMutationVariables = Exact<{
  noLoginDays: number;
  onboardingDays: number;
  usagePeriodDays: number;
  usageDropPercent: number;
  usageMinLogins: number;
  apiFailurePercent: number;
  apiMinFailures: number;
  repeatedInquiries: number;
  unresolvedDays: number;
}>;


export type ChangeDetectionThresholdsMutation = { changeDetectionThresholds: { checkedAt: string | null } };

export type DetectionQueryVariables = Exact<{ [key: string]: never; }>;


export type DetectionQuery = { detection: { conditions: Array<{ kind: IssueKind, title: string, condition: string }>, thresholds: Array<{ key: string, label: string, unit: string, value: number, default: number, min: number, max: number }> } };

export type ErrorGroupQueryVariables = Exact<{
  key: string;
}>;


export type ErrorGroupQuery = { errorGroup: { errorClass: string | null, message: string | null, count: number, customerCount: number, firstAt: string, lastAt: string, affected: Array<{ count: number, firstAt: string, lastAt: string, requestId: string | null, customer: { id: string, name: string }, inquiries: Array<{ id: string, subject: string, status: InquiryStatus }> }> }, dashboard: { customersWithoutData: number } };

export type ErrorGroupsQueryVariables = Exact<{ [key: string]: never; }>;


export type ErrorGroupsQuery = { errorGroups: Array<{ key: string, errorClass: string | null, message: string | null, count: number, customerCount: number, lastAt: string }> };

export type SaveImprovementMutationVariables = Exact<{
  improvementId?: string | number | null | undefined;
  title: string;
  kind: ImprovementKind;
  priority: ImprovementPriority;
  status: ImprovementStatus;
  category: InquiryCategory;
  keyword?: string | null | undefined;
  expectedEffect: string;
  result?: string | null | undefined;
  doneOn?: string | null | undefined;
  assigneeId?: string | number | null | undefined;
}>;


export type SaveImprovementMutation = { saveImprovement: { id: string } };

export type ImprovementQueryVariables = Exact<{
  id: string | number;
}>;


export type ImprovementQuery = { improvement: { id: string, title: string, kind: ImprovementKind, priority: ImprovementPriority, status: ImprovementStatus, category: InquiryCategory, keyword: string | null, expectedEffect: string, result: string | null, doneOn: string | null, assignee: { id: string, name: string } | null, comparison: { days: number, before: number, after: number } | null, recentInquiries: Array<{ id: string, subject: string, receivedAt: string, customer: { name: string } }> }, members: Array<{ id: string, name: string }> };

export type MembersForImprovementQueryVariables = Exact<{ [key: string]: never; }>;


export type MembersForImprovementQuery = { members: Array<{ id: string, name: string }> };

export type ImprovementsQueryVariables = Exact<{ [key: string]: never; }>;


export type ImprovementsQuery = { inquiryTrends: { ratedRuns: number, helpfulRuns: number, categories: Array<{ category: InquiryCategory, count: number, previousCount: number }>, causes: Array<{ cause: UnhelpfulCause, count: number }> }, improvements: Array<{ id: string, title: string, kind: ImprovementKind, priority: ImprovementPriority, status: ImprovementStatus, category: InquiryCategory, assignee: { name: string } | null }> };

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

export type EraseInquiryMessageMutationVariables = Exact<{
  messageId: string | number;
}>;


export type EraseInquiryMessageMutation = { eraseInquiryMessage: { id: string } };

export type RenewRequesterLinkMutationVariables = Exact<{
  inquiryId: string | number;
}>;


export type RenewRequesterLinkMutation = { renewRequesterLink: { id: string } };

export type CustomerNameQueryVariables = Exact<{
  id: string | number;
}>;


export type CustomerNameQuery = { customer: { id: string, name: string } };

export type InquiryQueryVariables = Exact<{
  id: string | number;
}>;


export type InquiryQuery = { inquiry: { id: string, subject: string, category: InquiryCategory, status: InquiryStatus, requesterName: string, requestId: string | null, receivedAt: string, firstRepliedAt: string | null, resolvedAt: string | null, closedAt: string | null, requesterToken: string | null, latestAgentRun: { id: string, helpful: boolean | null, unhelpfulCause: UnhelpfulCause | null, status: AgentRunStatus, action: AgentAction | null, reply: string | null, problem: string | null, mock: boolean, createdAt: string, facts: Array<string>, guesses: Array<string>, missing: Array<string>, nextSteps: Array<string>, sources: Array<{ key: string, title: string }> } | null, related: { articles: Array<{ id: string, title: string, audience: ArticleAudience, publishedAt: string | null }>, inquiries: Array<{ id: string, subject: string, customer: { name: string } }>, investigations: Array<{ id: string, title: string, customer: { name: string } }> }, investigation: { id: string, concludedAt: string | null, assignee: { name: string } | null } | null, customer: { id: string, name: string }, assignee: { id: string, name: string } | null, messages: Array<{ id: string, authorKind: MessageAuthor, authorName: string | null, internal: boolean, body: string, createdAt: string }> }, members: Array<{ id: string, name: string }> };

export type InquiriesQueryVariables = Exact<{
  search?: string | null | undefined;
  status?: InquiryFilter | null | undefined;
  category?: InquiryCategory | null | undefined;
  mine?: boolean | null | undefined;
  page?: number | null | undefined;
}>;


export type InquiriesQuery = { inquiries: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, subject: string, category: InquiryCategory, status: InquiryStatus, receivedAt: string, firstRepliedAt: string | null, customer: { name: string }, assignee: { name: string } | null }> } };

export type StartInvestigationMutationVariables = Exact<{
  inquiryId?: string | number | null | undefined;
  customerId?: string | number | null | undefined;
  title?: string | null | undefined;
  requestId?: string | null | undefined;
}>;


export type StartInvestigationMutation = { startInvestigation: { id: string } };

export type RecordInvestigationEntryMutationVariables = Exact<{
  investigationId: string | number;
  kind: RecordableEntryKind;
  body: string;
}>;


export type RecordInvestigationEntryMutation = { recordInvestigationEntry: { id: string } };

export type HandOverInvestigationMutationVariables = Exact<{
  investigationId: string | number;
  toMemberId: string | number;
  body: string;
}>;


export type HandOverInvestigationMutation = { handOverInvestigation: { id: string } };

export type ConcludeInvestigationMutationVariables = Exact<{
  investigationId: string | number;
  cause: string;
  remedy: string;
  prevention?: string | null | undefined;
}>;


export type ConcludeInvestigationMutation = { concludeInvestigation: { id: string } };

export type ReopenInvestigationMutationVariables = Exact<{
  investigationId: string | number;
  reason: string;
}>;


export type ReopenInvestigationMutation = { reopenInvestigation: { id: string } };

export type EraseInvestigationEntryMutationVariables = Exact<{
  entryId: string | number;
}>;


export type EraseInvestigationEntryMutation = { eraseInvestigationEntry: { id: string } };

export type InvestigationQueryVariables = Exact<{
  id: string | number;
}>;


export type InvestigationQuery = { investigation: { id: string, title: string, requestId: string | null, cause: string | null, remedy: string | null, prevention: string | null, concludedAt: string | null, createdAt: string, customer: { id: string, name: string }, inquiry: { id: string, subject: string } | null, assignee: { id: string, name: string } | null, articles: Array<{ id: string, title: string }>, entries: Array<{ id: string, kind: InvestigationEntryKind, body: string, authorName: string, handedToName: string | null, createdAt: string }> }, members: Array<{ id: string, name: string, role: MemberRole }> };

export type InvestigationsQueryVariables = Exact<{
  concluded?: boolean | null | undefined;
  mine?: boolean | null | undefined;
  page?: number | null | undefined;
}>;


export type InvestigationsQuery = { investigations: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, title: string, cause: string | null, concludedAt: string | null, updatedAt: string, customer: { name: string }, assignee: { name: string } | null }> } };

export type HandleIssueMutationVariables = Exact<{
  issueId: string | number;
  status: IssueHandlingStatus;
  assigneeId?: string | number | null | undefined;
  outcome?: string | null | undefined;
}>;


export type HandleIssueMutation = { handleIssue: { id: string } };

export type IssueQueryVariables = Exact<{
  id: string | number;
}>;


export type IssueQuery = { issue: { id: string, title: string, condition: string, status: IssueStatus, summary: string, outcome: string | null, detectedAt: string, lastFoundAt: string, clearedAt: string | null, finishedAt: string | null, facts: Array<{ label: string, value: string }>, customer: { id: string, name: string }, assignee: { id: string, name: string } | null }, members: Array<{ id: string, name: string }> };

export type IssuesQueryVariables = Exact<{
  status?: IssueFilter | null | undefined;
  kind?: IssueKind | null | undefined;
  mine?: boolean | null | undefined;
  page?: number | null | undefined;
}>;


export type IssuesQuery = { issues: { totalCount: number, page: number, pageCount: number, nodes: Array<{ id: string, title: string, summary: string, status: IssueStatus, detectedAt: string, clearedAt: string | null, customer: { name: string }, assignee: { name: string } | null }> }, detection: { checkedAt: string | null } };

export type UpdateMemberRoleMutationVariables = Exact<{
  memberId: string | number;
  role: MemberRole;
}>;


export type UpdateMemberRoleMutation = { updateMemberRole: { id: string, role: MemberRole } };

export type UpdateMemberAccessMutationVariables = Exact<{
  memberId: string | number;
  active: boolean;
}>;


export type UpdateMemberAccessMutation = { updateMemberAccess: { id: string } };

export type MembersQueryVariables = Exact<{ [key: string]: never; }>;


export type MembersQuery = { members: Array<{ id: string, name: string, emailAddress: string, role: MemberRole, active: boolean }> };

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

export type RerunJobMutationVariables = Exact<{
  eventId: string | number;
  reason: string;
}>;


export type RerunJobMutation = { rerunJob: { id: string } };

export type RequestTraceQueryVariables = Exact<{
  id: string;
}>;


export type RequestTraceQuery = { requestTrace: { id: string, customers: Array<{ id: string, name: string, settings: Array<{ label: string, value: string }> }>, events: Array<{ id: string, occurredAt: string, title: string, failed: boolean, errorGroupKey: string | null, facts: Array<{ label: string, value: string }> }>, inquiries: Array<{ id: string, subject: string, receivedAt: string }>, investigations: Array<{ id: string, title: string, concludedAt: string | null }>, failedJob: { eventId: string, jobLabel: string, blockers: Array<string>, reasons: Array<string>, rerun: { status: JobRerunStatus, reason: string, requestedByName: string, createdAt: string, finishedAt: string | null, resultRequestId: string | null } | null } | null, jobRuns: Array<{ id: string, occurredAt: string, jobLabel: string, succeeded: boolean, rerun: boolean, message: string | null, requestId: string | null }> } };

export type SearchQueryVariables = Exact<{
  term: string;
}>;


export type SearchQuery = { search: { requestId: string | null, customers: { totalCount: number, nodes: Array<{ id: string, name: string, externalId: string }> }, inquiries: { totalCount: number, nodes: Array<{ id: string, subject: string, status: InquiryStatus, receivedAt: string, customer: { name: string } }> }, troubles: { totalCount: number, nodes: Array<{ id: string, occurredAt: string, jobLabel: string | null, errorClass: string | null, message: string | null, requestId: string | null, customer: { id: string, name: string } }> } } };

export type ViewerQueryVariables = Exact<{ [key: string]: never; }>;


export type ViewerQuery = { viewer: { organizationName: string, canManageMembers: boolean, canHandleInquiries: boolean, canHandleIssues: boolean, canInvestigate: boolean, canWriteArticles: boolean, canRerunJobs: boolean, canViewAuditLogs: boolean, canManageImprovements: boolean, canEraseRecords: boolean, canManageDetection: boolean, member: { id: string, name: string, role: MemberRole } } };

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

export const StartAgentRunDocument = new TypedDocumentString(`
    mutation StartAgentRun($inquiryId: ID!) {
  startAgentRun(inquiryId: $inquiryId) {
    id
  }
}
    `) as unknown as TypedDocumentString<StartAgentRunMutation, StartAgentRunMutationVariables>;
export const RateAgentRunDocument = new TypedDocumentString(`
    mutation RateAgentRun($runId: ID!, $helpful: Boolean!, $cause: UnhelpfulCause) {
  rateAgentRun(agentRunId: $runId, helpful: $helpful, unhelpfulCause: $cause) {
    id
  }
}
    `) as unknown as TypedDocumentString<RateAgentRunMutation, RateAgentRunMutationVariables>;
export const AiReportDocument = new TypedDocumentString(`
    query AiReport($split: String) {
  aiReport(split: $split) {
    totalCases
    runsToday
    runsPerDay
    usage {
      model
      runs
      modelCalls
      inputTokens
      outputTokens
      troubled
      paidTierDollars
    }
    versions {
      model
      promptVersion
      measuredAt
      measured
      passed
      actionPassed
      sourcesPassed
      mentionsPassed
      forbidden
      answeredInsteadOfHandingOver
      averageSeconds
      averageTokens
      outcomes {
        caseId
        subject
        why
        expected
        action
        actionPassed
        sourcesPassed
        mentionsPassed
        forbidden
        passed
        problem
        reply
      }
    }
  }
}
    `) as unknown as TypedDocumentString<AiReportQuery, AiReportQueryVariables>;
export const SaveArticleDocument = new TypedDocumentString(`
    mutation SaveArticle($articleId: ID, $investigationId: ID, $title: String!, $body: String!, $category: InquiryCategory!, $audience: ArticleAudience!, $published: Boolean!) {
  saveArticle(
    articleId: $articleId
    investigationId: $investigationId
    title: $title
    body: $body
    category: $category
    audience: $audience
    published: $published
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<SaveArticleMutation, SaveArticleMutationVariables>;
export const ArticlesDocument = new TypedDocumentString(`
    query Articles($search: String, $category: InquiryCategory, $page: Int) {
  articles(search: $search, category: $category, page: $page) {
    totalCount
    page
    pageCount
    nodes {
      id
      title
      category
      audience
      publishedAt
      updatedAt
    }
  }
}
    `) as unknown as TypedDocumentString<ArticlesQuery, ArticlesQueryVariables>;
export const ArticleDocument = new TypedDocumentString(`
    query Article($id: ID!) {
  article(id: $id) {
    id
    title
    body
    category
    audience
    publishedAt
    updatedAt
    author {
      name
    }
    investigation {
      id
      title
    }
  }
}
    `) as unknown as TypedDocumentString<ArticleQuery, ArticleQueryVariables>;
export const ArticleSourceDocument = new TypedDocumentString(`
    query ArticleSource($id: ID!) {
  investigation(id: $id) {
    id
    title
    cause
    remedy
    inquiry {
      category
    }
  }
}
    `) as unknown as TypedDocumentString<ArticleSourceQuery, ArticleSourceQueryVariables>;
export const AuditLogsDocument = new TypedDocumentString(`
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
    `) as unknown as TypedDocumentString<AuditLogsQuery, AuditLogsQueryVariables>;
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
    checks {
      kind
      title
      state
      summary
    }
    openIssues {
      id
      title
      status
      summary
      assignee {
        name
      }
    }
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
    query Customers($search: String, $dataStatus: CustomerDataFilter, $needsSupport: Boolean, $sort: CustomerSort, $page: Int) {
  customers(
    search: $search
    dataStatus: $dataStatus
    needsSupport: $needsSupport
    sort: $sort
    page: $page
  ) {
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
      issues {
        id
        title
      }
    }
  }
}
    `) as unknown as TypedDocumentString<CustomersQuery, CustomersQueryVariables>;
export const DashboardDocument = new TypedDocumentString(`
    query Dashboard {
  dashboard {
    customerCount
    customersWithoutData
    customersNeedingSupport
    unassignedIssues
    unfinishedInquiries
    unansweredInquiries
    firstReplyTime {
      value
      total
    }
    resolutionTime {
      value
      total
    }
    resolutionRate {
      value
      count
      total
      excluded
    }
    onboardingRate {
      value
      count
      total
      excluded
    }
    apiErrorRate {
      value
      count
      total
      excluded
    }
    batchFailureRate {
      value
      count
      total
      excluded
    }
    categories {
      category
      count
      resolutionRate {
        value
        count
        total
        excluded
      }
    }
    weeklyInquiries {
      startsOn
      endsOn
      count
    }
    features {
      key
      label
      rate {
        value
        count
        total
        excluded
      }
    }
  }
}
    `) as unknown as TypedDocumentString<DashboardQuery, DashboardQueryVariables>;
export const ChangeDetectionThresholdsDocument = new TypedDocumentString(`
    mutation ChangeDetectionThresholds($noLoginDays: Int!, $onboardingDays: Int!, $usagePeriodDays: Int!, $usageDropPercent: Int!, $usageMinLogins: Int!, $apiFailurePercent: Int!, $apiMinFailures: Int!, $repeatedInquiries: Int!, $unresolvedDays: Int!) {
  changeDetectionThresholds(
    noLoginDays: $noLoginDays
    onboardingDays: $onboardingDays
    usagePeriodDays: $usagePeriodDays
    usageDropPercent: $usageDropPercent
    usageMinLogins: $usageMinLogins
    apiFailurePercent: $apiFailurePercent
    apiMinFailures: $apiMinFailures
    repeatedInquiries: $repeatedInquiries
    unresolvedDays: $unresolvedDays
  ) {
    checkedAt
  }
}
    `) as unknown as TypedDocumentString<ChangeDetectionThresholdsMutation, ChangeDetectionThresholdsMutationVariables>;
export const DetectionDocument = new TypedDocumentString(`
    query Detection {
  detection {
    conditions {
      kind
      title
      condition
    }
    thresholds {
      key
      label
      unit
      value
      default
      min
      max
    }
  }
}
    `) as unknown as TypedDocumentString<DetectionQuery, DetectionQueryVariables>;
export const ErrorGroupDocument = new TypedDocumentString(`
    query ErrorGroup($key: String!) {
  errorGroup(key: $key) {
    errorClass
    message
    count
    customerCount
    firstAt
    lastAt
    affected {
      count
      firstAt
      lastAt
      requestId
      customer {
        id
        name
      }
      inquiries {
        id
        subject
        status
      }
    }
  }
  dashboard {
    customersWithoutData
  }
}
    `) as unknown as TypedDocumentString<ErrorGroupQuery, ErrorGroupQueryVariables>;
export const ErrorGroupsDocument = new TypedDocumentString(`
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
    `) as unknown as TypedDocumentString<ErrorGroupsQuery, ErrorGroupsQueryVariables>;
export const SaveImprovementDocument = new TypedDocumentString(`
    mutation SaveImprovement($improvementId: ID, $title: String!, $kind: ImprovementKind!, $priority: ImprovementPriority!, $status: ImprovementStatus!, $category: InquiryCategory!, $keyword: String, $expectedEffect: String!, $result: String, $doneOn: ISO8601Date, $assigneeId: ID) {
  saveImprovement(
    improvementId: $improvementId
    title: $title
    kind: $kind
    priority: $priority
    status: $status
    category: $category
    keyword: $keyword
    expectedEffect: $expectedEffect
    result: $result
    doneOn: $doneOn
    assigneeId: $assigneeId
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<SaveImprovementMutation, SaveImprovementMutationVariables>;
export const ImprovementDocument = new TypedDocumentString(`
    query Improvement($id: ID!) {
  improvement(id: $id) {
    id
    title
    kind
    priority
    status
    category
    keyword
    expectedEffect
    result
    doneOn
    assignee {
      id
      name
    }
    comparison {
      days
      before
      after
    }
    recentInquiries {
      id
      subject
      receivedAt
      customer {
        name
      }
    }
  }
  members {
    id
    name
  }
}
    `) as unknown as TypedDocumentString<ImprovementQuery, ImprovementQueryVariables>;
export const MembersForImprovementDocument = new TypedDocumentString(`
    query MembersForImprovement {
  members {
    id
    name
  }
}
    `) as unknown as TypedDocumentString<MembersForImprovementQuery, MembersForImprovementQueryVariables>;
export const ImprovementsDocument = new TypedDocumentString(`
    query Improvements {
  inquiryTrends {
    ratedRuns
    helpfulRuns
    categories {
      category
      count
      previousCount
    }
    causes {
      cause
      count
    }
  }
  improvements {
    id
    title
    kind
    priority
    status
    category
    assignee {
      name
    }
  }
}
    `) as unknown as TypedDocumentString<ImprovementsQuery, ImprovementsQueryVariables>;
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
export const EraseInquiryMessageDocument = new TypedDocumentString(`
    mutation EraseInquiryMessage($messageId: ID!) {
  eraseInquiryMessage(messageId: $messageId) {
    id
  }
}
    `) as unknown as TypedDocumentString<EraseInquiryMessageMutation, EraseInquiryMessageMutationVariables>;
export const RenewRequesterLinkDocument = new TypedDocumentString(`
    mutation RenewRequesterLink($inquiryId: ID!) {
  renewRequesterLink(inquiryId: $inquiryId) {
    id
  }
}
    `) as unknown as TypedDocumentString<RenewRequesterLinkMutation, RenewRequesterLinkMutationVariables>;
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
    latestAgentRun {
      id
      helpful
      unhelpfulCause
      status
      action
      reply
      problem
      mock
      createdAt
      facts
      guesses
      missing
      nextSteps
      sources {
        key
        title
      }
    }
    receivedAt
    firstRepliedAt
    resolvedAt
    closedAt
    requesterToken
    related {
      articles {
        id
        title
        audience
        publishedAt
      }
      inquiries {
        id
        subject
        customer {
          name
        }
      }
      investigations {
        id
        title
        customer {
          name
        }
      }
    }
    investigation {
      id
      concludedAt
      assignee {
        name
      }
    }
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
export const StartInvestigationDocument = new TypedDocumentString(`
    mutation StartInvestigation($inquiryId: ID, $customerId: ID, $title: String, $requestId: String) {
  startInvestigation(
    inquiryId: $inquiryId
    customerId: $customerId
    title: $title
    requestId: $requestId
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<StartInvestigationMutation, StartInvestigationMutationVariables>;
export const RecordInvestigationEntryDocument = new TypedDocumentString(`
    mutation RecordInvestigationEntry($investigationId: ID!, $kind: RecordableEntryKind!, $body: String!) {
  recordInvestigationEntry(
    investigationId: $investigationId
    kind: $kind
    body: $body
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<RecordInvestigationEntryMutation, RecordInvestigationEntryMutationVariables>;
export const HandOverInvestigationDocument = new TypedDocumentString(`
    mutation HandOverInvestigation($investigationId: ID!, $toMemberId: ID!, $body: String!) {
  handOverInvestigation(
    investigationId: $investigationId
    toMemberId: $toMemberId
    body: $body
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<HandOverInvestigationMutation, HandOverInvestigationMutationVariables>;
export const ConcludeInvestigationDocument = new TypedDocumentString(`
    mutation ConcludeInvestigation($investigationId: ID!, $cause: String!, $remedy: String!, $prevention: String) {
  concludeInvestigation(
    investigationId: $investigationId
    cause: $cause
    remedy: $remedy
    prevention: $prevention
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<ConcludeInvestigationMutation, ConcludeInvestigationMutationVariables>;
export const ReopenInvestigationDocument = new TypedDocumentString(`
    mutation ReopenInvestigation($investigationId: ID!, $reason: String!) {
  reopenInvestigation(investigationId: $investigationId, reason: $reason) {
    id
  }
}
    `) as unknown as TypedDocumentString<ReopenInvestigationMutation, ReopenInvestigationMutationVariables>;
export const EraseInvestigationEntryDocument = new TypedDocumentString(`
    mutation EraseInvestigationEntry($entryId: ID!) {
  eraseInvestigationEntry(entryId: $entryId) {
    id
  }
}
    `) as unknown as TypedDocumentString<EraseInvestigationEntryMutation, EraseInvestigationEntryMutationVariables>;
export const InvestigationDocument = new TypedDocumentString(`
    query Investigation($id: ID!) {
  investigation(id: $id) {
    id
    title
    requestId
    cause
    remedy
    prevention
    concludedAt
    createdAt
    customer {
      id
      name
    }
    inquiry {
      id
      subject
    }
    assignee {
      id
      name
    }
    articles {
      id
      title
    }
    entries {
      id
      kind
      body
      authorName
      handedToName
      createdAt
    }
  }
  members {
    id
    name
    role
  }
}
    `) as unknown as TypedDocumentString<InvestigationQuery, InvestigationQueryVariables>;
export const InvestigationsDocument = new TypedDocumentString(`
    query Investigations($concluded: Boolean, $mine: Boolean, $page: Int) {
  investigations(concluded: $concluded, mine: $mine, page: $page) {
    totalCount
    page
    pageCount
    nodes {
      id
      title
      cause
      concludedAt
      updatedAt
      customer {
        name
      }
      assignee {
        name
      }
    }
  }
}
    `) as unknown as TypedDocumentString<InvestigationsQuery, InvestigationsQueryVariables>;
export const HandleIssueDocument = new TypedDocumentString(`
    mutation HandleIssue($issueId: ID!, $status: IssueHandlingStatus!, $assigneeId: ID, $outcome: String) {
  handleIssue(
    issueId: $issueId
    status: $status
    assigneeId: $assigneeId
    outcome: $outcome
  ) {
    id
  }
}
    `) as unknown as TypedDocumentString<HandleIssueMutation, HandleIssueMutationVariables>;
export const IssueDocument = new TypedDocumentString(`
    query Issue($id: ID!) {
  issue(id: $id) {
    id
    title
    condition
    status
    summary
    facts {
      label
      value
    }
    outcome
    detectedAt
    lastFoundAt
    clearedAt
    finishedAt
    customer {
      id
      name
    }
    assignee {
      id
      name
    }
  }
  members {
    id
    name
  }
}
    `) as unknown as TypedDocumentString<IssueQuery, IssueQueryVariables>;
export const IssuesDocument = new TypedDocumentString(`
    query Issues($status: IssueFilter, $kind: IssueKind, $mine: Boolean, $page: Int) {
  issues(status: $status, kind: $kind, mine: $mine, page: $page) {
    totalCount
    page
    pageCount
    nodes {
      id
      title
      summary
      status
      detectedAt
      clearedAt
      customer {
        name
      }
      assignee {
        name
      }
    }
  }
  detection {
    checkedAt
  }
}
    `) as unknown as TypedDocumentString<IssuesQuery, IssuesQueryVariables>;
export const UpdateMemberRoleDocument = new TypedDocumentString(`
    mutation UpdateMemberRole($memberId: ID!, $role: MemberRole!) {
  updateMemberRole(memberId: $memberId, role: $role) {
    id
    role
  }
}
    `) as unknown as TypedDocumentString<UpdateMemberRoleMutation, UpdateMemberRoleMutationVariables>;
export const UpdateMemberAccessDocument = new TypedDocumentString(`
    mutation UpdateMemberAccess($memberId: ID!, $active: Boolean!) {
  updateMemberAccess(memberId: $memberId, active: $active) {
    id
  }
}
    `) as unknown as TypedDocumentString<UpdateMemberAccessMutation, UpdateMemberAccessMutationVariables>;
export const MembersDocument = new TypedDocumentString(`
    query Members {
  members(includeInactive: true) {
    id
    name
    emailAddress
    role
    active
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
export const RerunJobDocument = new TypedDocumentString(`
    mutation RerunJob($eventId: ID!, $reason: String!) {
  rerunJob(eventId: $eventId, reason: $reason) {
    id
  }
}
    `) as unknown as TypedDocumentString<RerunJobMutation, RerunJobMutationVariables>;
export const RequestTraceDocument = new TypedDocumentString(`
    query RequestTrace($id: String!) {
  requestTrace(id: $id) {
    id
    customers {
      id
      name
      settings {
        label
        value
      }
    }
    events {
      id
      occurredAt
      title
      failed
      errorGroupKey
      facts {
        label
        value
      }
    }
    inquiries {
      id
      subject
      receivedAt
    }
    investigations {
      id
      title
      concludedAt
    }
    failedJob {
      eventId
      jobLabel
      blockers
      reasons
      rerun {
        status
        reason
        requestedByName
        createdAt
        finishedAt
        resultRequestId
      }
    }
    jobRuns {
      id
      occurredAt
      jobLabel
      succeeded
      rerun
      message
      requestId
    }
  }
}
    `) as unknown as TypedDocumentString<RequestTraceQuery, RequestTraceQueryVariables>;
export const SearchDocument = new TypedDocumentString(`
    query Search($term: String!) {
  search(term: $term) {
    requestId
    customers {
      totalCount
      nodes {
        id
        name
        externalId
      }
    }
    inquiries {
      totalCount
      nodes {
        id
        subject
        status
        receivedAt
        customer {
          name
        }
      }
    }
    troubles {
      totalCount
      nodes {
        id
        occurredAt
        jobLabel
        errorClass
        message
        requestId
        customer {
          id
          name
        }
      }
    }
  }
}
    `) as unknown as TypedDocumentString<SearchQuery, SearchQueryVariables>;
export const ViewerDocument = new TypedDocumentString(`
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
    `) as unknown as TypedDocumentString<ViewerQuery, ViewerQueryVariables>;