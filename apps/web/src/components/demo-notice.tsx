import Link from "next/link";
import { connection } from "next/server";
import { FillDemoAccount } from "@/features/auth/fill-demo-account";

const GUIDE_URL =
  "https://github.com/ukigumo-shiina3/customer-reliability-platform#3分で試す手順";

type Props = { showAccounts?: boolean };

/** What visitors of the public demo must know before they write anything. */
export async function DemoNotice({ showAccounts = false }: Props) {
  // Decided where the app runs, not where it was built.
  await connection();
  if (process.env.PUBLIC_DEMO !== "1") return null;
  return (
    <div className="rounded-lg border border-amber-300 bg-amber-50 p-3 text-sm leading-6">
      <p>
        公開デモです（架空データ）。入力はほかの人にも見えるため、個人情報は書かないでください。毎日4時に元へ戻ります。
      </p>
      {showAccounts && (
        <div className="mt-2 flex flex-col items-start gap-2">
          <FillDemoAccount
            emailAddress="cre@hinata.example"
            password="demo-password-1234"
          />
          <p>
            どこから見ればよいかは、
            <a
              className="underline"
              href={GUIDE_URL}
              target="_blank"
              rel="noopener"
            >
              3分で試す手順
            </a>
            にあります。
            <Link className="underline" href="/tour" target="_blank">
              動画で見る
            </Link>
            こともできます（どちらも別のタブで開きます）。
          </p>
        </div>
      )}
    </div>
  );
}
