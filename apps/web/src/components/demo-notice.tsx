import { connection } from "next/server";

const GUIDE_URL =
  "https://github.com/ukigumo-shiina3/customer-reliability-platform#3分で見る手順";

type Props = { showAccounts?: boolean };

/** What visitors of the public demo must know before they write anything. */
export async function DemoNotice({ showAccounts = false }: Props) {
  // Decided where the app runs, not where it was built.
  await connection();
  if (process.env.PUBLIC_DEMO !== "1") return null;
  return (
    <div className="rounded-lg border border-amber-300 bg-amber-50 p-3 text-sm leading-6">
      <p>
        公開デモです。データはすべて架空です。自由に操作できますが、書いた内容はほかの人にも見えるため、個人情報は書かないでください。毎日4時に、最初の状態に戻ります。
      </p>
      {showAccounts && (
        <p className="mt-2">
          メールアドレスは
          <code className="break-all">cre@hinata.example</code>、パスワードは
          <code className="break-all">demo-password-1234</code>
          で入れます。どこから見ればよいかは、
          <a className="underline" href={GUIDE_URL}>
            3分で見る手順
          </a>
          にあります。
        </p>
      )}
    </div>
  );
}
