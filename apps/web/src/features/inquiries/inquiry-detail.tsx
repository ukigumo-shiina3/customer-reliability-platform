import Link from "next/link";
import { notFound } from "next/navigation";
import { PageHeader } from "@/components/page-header";
import { Section } from "@/components/section";
import { graphql } from "@/gql";
import type { InquiryQuery } from "@/gql/graphql";
import { StartInvestigation } from "@/features/investigations/start-form";
import { RequestLink } from "@/features/requests/request-link";
import { AgentProposal } from "@/features/agent/agent-proposal";
import { getViewer } from "@/features/shell/viewer";
import { formatDateTime } from "@/lib/format";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { executeAsViewer } from "@/lib/session";
import {
  closeInquiry,
  organizeInquiry,
  replyToInquiry,
  eraseMessage,
  renewRequesterLink,
} from "./actions";
import { InquiryStatusBadge } from "./inquiry-status";
import { INQUIRY_CATEGORIES } from "./labels";
import { CloseForm, OrganizeForm } from "./manage-forms";
import { MessageList } from "./message-list";
import { RelatedKnowledge } from "./related-knowledge";
import { ReplyForm } from "./reply-form";
import { RequesterLink } from "./requester-link";

const InquiryQuery = graphql(`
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
`);

type Inquiry = InquiryQuery["inquiry"];

export async function InquiryDetail({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  const [{ inquiry, members }, viewer] = await Promise.all([
    loadInquiry(id),
    getViewer(),
  ]);
  const finished = inquiry.status === "RESOLVED" || inquiry.status === "CLOSED";
  const authorNames = new Map(
    inquiry.messages.map((message) => [message.id, message.authorName]),
  );

  return (
    <>
      <PageHeader
        title={inquiry.subject}
        description={
          <span className="flex flex-wrap items-center gap-x-3 gap-y-1">
            <InquiryStatusBadge status={inquiry.status} />
            {inquiry.customer.name}
          </span>
        }
      />
      <div className="grid items-start gap-5 lg:grid-cols-3">
        <div className="flex min-w-0 flex-col gap-4 lg:col-span-2">
          <MessageList
            erase={viewer.canEraseRecords ? eraseMessage : undefined}
            messages={inquiry.messages}
            nameOf={(message) =>
              message.authorKind === "REQUESTER"
                ? inquiry.requesterName
                : (authorNames.get(message.id) ?? "担当者")
            }
          />
          {viewer.canHandleInquiries && (
            <ReplyForm
              draft={inquiry.latestAgentRun?.reply}
              // Starts empty again once the message is in the conversation.
              key={inquiry.messages.length}
              inquiryId={inquiry.id}
              action={replyToInquiry}
            />
          )}
        </div>
        <div className="flex min-w-0 flex-col gap-5">
          <Section title="対応">
            {viewer.canHandleInquiries ? (
              <div className="flex flex-col gap-5">
                <OrganizeForm
                  inquiryId={inquiry.id}
                  category={inquiry.category}
                  assigneeId={inquiry.assignee?.id}
                  members={Object.fromEntries(
                    members.map((member) => [member.id, member.name]),
                  )}
                  action={organizeInquiry}
                />
                {!finished && (
                  <CloseForm inquiryId={inquiry.id} action={closeInquiry} />
                )}
              </div>
            ) : (
              <dl className="flex flex-col gap-3 text-sm">
                <Fact label="担当者">{inquiry.assignee?.name ?? "未定"}</Fact>
                <Fact label="種類">{INQUIRY_CATEGORIES[inquiry.category]}</Fact>
              </dl>
            )}
          </Section>
          {inquiry.requesterToken && (
            <Section title="相手に送るページ">
              <RequesterLink
                inquiryId={inquiry.id}
                renew={renewRequesterLink}
                path={`/r/${encodeURIComponent(inquiry.requesterToken)}`}
              />
            </Section>
          )}
          <AgentProposal
            inquiryId={inquiry.id}
            run={inquiry.latestAgentRun}
            canStart={viewer.canHandleInquiries && !finished}
            canRate={viewer.canHandleInquiries}
          />
          <Section title="参考になりそうな記録" note="文章が似ているものです。">
            <RelatedKnowledge related={inquiry.related} />
          </Section>
          <Section title="調査">
            <InvestigationLink
              inquiry={inquiry}
              canStart={viewer.canInvestigate}
            />
          </Section>
          <Section title="記録">
            <Facts inquiry={inquiry} />
          </Section>
        </div>
      </div>
    </>
  );
}

type InvestigationLinkProps = { inquiry: Inquiry; canStart: boolean };

function InvestigationLink({ inquiry, canStart }: InvestigationLinkProps) {
  const { investigation } = inquiry;
  if (investigation) {
    return (
      <p className="text-sm">
        <Link
          href={`/investigations/${investigation.id}`}
          className="font-medium text-primary underline-offset-4 hover:underline"
        >
          {investigation.concludedAt ? "調査の結論を見る" : "調査の記録を見る"}
        </Link>
        <span className="mt-1 block text-muted-foreground">
          担当：{investigation.assignee?.name ?? "未定"}
        </span>
      </p>
    );
  }
  return canStart ? (
    <StartInvestigation inquiryId={inquiry.id} />
  ) : (
    <p className="text-sm text-muted-foreground">調査はしていません。</p>
  );
}

async function loadInquiry(id: string) {
  try {
    return await executeAsViewer(InquiryQuery, { id });
  } catch (error) {
    if (error instanceof GraphQLRequestError && error.code === "NOT_FOUND") {
      notFound();
    }
    throw error;
  }
}

function Facts({ inquiry }: { inquiry: Inquiry }) {
  return (
    <dl className="flex flex-col gap-3 text-sm">
      <Fact label="顧客">
        <Link
          href={`/customers/${inquiry.customer.id}`}
          className="text-primary underline-offset-4 hover:underline"
        >
          {inquiry.customer.name}
        </Link>
      </Fact>
      <Fact label="受付">{formatDateTime(inquiry.receivedAt)}</Fact>
      <Fact label="最初の回答">
        {inquiry.firstRepliedAt
          ? formatDateTime(inquiry.firstRepliedAt)
          : "まだ回答していません"}
      </Fact>
      {inquiry.resolvedAt && (
        <Fact label="解決の確認">{formatDateTime(inquiry.resolvedAt)}</Fact>
      )}
      {inquiry.closedAt && (
        <Fact label="対応の終了">{formatDateTime(inquiry.closedAt)}</Fact>
      )}
      {inquiry.requestId && (
        <Fact label="リクエストID（調査用の番号）">
          <span className="font-mono text-xs break-all">
            <RequestLink id={inquiry.requestId} />
          </span>
        </Fact>
      )}
    </dl>
  );
}

function Fact({
  label,
  children,
}: {
  label: string;
  children: React.ReactNode;
}) {
  return (
    <div>
      <dt className="text-muted-foreground">{label}</dt>
      <dd className="font-medium">{children}</dd>
    </div>
  );
}
