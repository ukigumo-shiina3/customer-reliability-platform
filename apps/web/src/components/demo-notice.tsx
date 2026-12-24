import { connection } from "next/server";

type Props = { showAccounts?: boolean };

/** What visitors of the public demo must know before they write anything. */
export async function DemoNotice({ showAccounts = false }: Props) {
  // Decided where the app runs, not where it was built.
  await connection();
  if (process.env.PUBLIC_DEMO !== "1") return null;
  return (
    <div className="rounded-lg border border-amber-300 bg-amber-50 p-3 text-sm leading-6">
      <p>
        公開デモです。データはすべて架空で、書いた内容はほかの人にも見え、毎日消えます。個人情報は書かないでください。
      </p>
      {showAccounts && (
        <p className="mt-2">
          <code className="break-all">cs@hinata.example</code>
          などのデモ用アカウントで入れます。パスワードは
          <code className="break-all">demo-password-1234</code>です。
        </p>
      )}
    </div>
  );
}
