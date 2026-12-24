import { MessageList } from "@/features/inquiries/message-list";
import { graphql } from "@/gql";
import type { InquiryStatus } from "@/gql/graphql";
import { execute, GraphQLRequestError } from "@/lib/graphql/execute";
import { confirmResolved, sendReply } from "./actions";
import { ConfirmForm, RequesterReplyForm } from "./requester-forms";

const RequesterInquiryQuery = graphql(`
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
`);

const STATUS_TEXT: Record<InquiryStatus, string> = {
  OPEN: "受け付けました。担当者が確認しています。",
  IN_PROGRESS: "担当者が確認しています。",
  WAITING: "担当者から回答が届いています。",
  RESOLVED: "解決済みです。ご連絡ありがとうございました。",
  CLOSED: "対応を終了しました。続けてご連絡いただくと、再開します。",
};

export async function RequesterInquiry({
  params,
}: {
  params: Promise<{ token: string }>;
}) {
  const token = decodeURIComponent((await params).token);
  const inquiry = await loadInquiry(token);
  if (typeof inquiry === "string") {
    return (
      <div role="alert">
        <h1 className="text-xl font-semibold">ページを表示できません</h1>
        <p className="mt-3 leading-7">{inquiry}</p>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-5">
      <div>
        <p className="text-sm text-muted-foreground">
          {inquiry.organizationName} サポート窓口
        </p>
        <h1 className="mt-1 text-xl font-semibold">{inquiry.subject}</h1>
        <p role="status" className="mt-2">
          {STATUS_TEXT[inquiry.status]}
        </p>
      </div>
      <MessageList
        messages={inquiry.messages}
        nameOf={(message) =>
          message.authorKind === "REQUESTER" ? "お客さま" : "サポート担当"
        }
      />
      {inquiry.confirmable && (
        <ConfirmForm token={token} action={confirmResolved} />
      )}
      <RequesterReplyForm
        key={inquiry.messages.length}
        token={token}
        action={sendReply}
      />
    </div>
  );
}

/** Returns the reason as text when the page cannot be shown. */
async function loadInquiry(token: string) {
  try {
    return (await execute(RequesterInquiryQuery, { token })).requesterInquiry;
  } catch (error) {
    if (!(error instanceof GraphQLRequestError)) throw error;
    if (error.code) return error.message;
    console.error("could not load the requester's page:", error.message);
    return "システムに接続できませんでした。時間をおいてもう一度お試しください。";
  }
}
