import { EraseForm } from "@/components/erase-form";
import type { MessageAuthor } from "@/gql/graphql";
import { formatDateTime } from "@/lib/format";
import type { FormAction } from "@/lib/use-action-form";
import { cn } from "@/lib/utils";

export type Message = {
  id: string;
  authorKind: MessageAuthor;
  body: string;
  createdAt: string;
  internal?: boolean;
};

type Props = {
  messages: Message[];
  nameOf: (message: Message) => string;
  /** Given only to people who may remove what was written. */
  erase?: FormAction;
};

/** A conversation, oldest first. Notes for staff only are marked as such. */
export function MessageList({ messages, nameOf, erase }: Props) {
  return (
    <ol className="flex flex-col gap-4">
      {messages.map((message) => (
        <li
          key={message.id}
          className={cn(
            "rounded-xl border p-4",
            message.internal
              ? "border-dashed border-amber-400 bg-amber-50"
              : message.authorKind === "STAFF"
                ? "border-blue-200 bg-blue-50/60"
                : "bg-card",
          )}
        >
          <p className="flex flex-wrap items-baseline gap-x-3 text-sm">
            <span className="font-medium">{nameOf(message)}</span>
            {message.internal && (
              <span className="font-medium text-amber-900">
                社内メモ（相手には見えません）
              </span>
            )}
            <time
              dateTime={message.createdAt}
              className="text-muted-foreground"
            >
              {formatDateTime(message.createdAt)}
            </time>
          </p>
          <p className="mt-2 leading-7 break-words whitespace-pre-wrap">
            {message.body}
          </p>
          {erase && <EraseForm id={message.id} action={erase} />}
        </li>
      ))}
    </ol>
  );
}
