import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";
import { SCREEN_GROUPS } from "@/features/guide/screens";

export const metadata: Metadata = { title: "操作マニュアル" };

// Follows PERMISSIONS in the API's Membership.
const ROLES = [
  { name: "閲覧者", text: "すべての画面を見る（操作の記録を除く）" },
  {
    name: "CS",
    text: "閲覧者の範囲に加えて、課題と問い合わせへの対応、調査、記事、改善施策",
  },
  { name: "CRE", text: "CSの範囲に加えて、失敗した処理の再実行" },
  {
    name: "管理者",
    text: "CREの範囲に加えて、メンバーと課題の条件の変更、書いた内容の削除、操作の記録の確認",
  },
];

/** Explains every item of the menu. Needs neither a login nor the API. */
export default function GuidePage() {
  return (
    <main className="mx-auto flex max-w-5xl flex-col gap-12 px-4 py-10">
      <header className="flex flex-col items-start gap-4">
        <p className="text-sm text-slate-600">コマリゴト</p>
        <h1 className="text-2xl font-semibold">操作マニュアル</h1>
        <p className="leading-7 text-muted-foreground">
          メニューの項目ごとに、何の画面か、どう操作するかをまとめました。はじめての方は、先に動画で全体の流れを見るのがおすすめです。画像のデータはすべて架空です。
        </p>
        <div className="flex flex-wrap gap-3">
          <Link href="/tour" className={buttonVariants({ variant: "outline" })}>
            動画で流れを見る
          </Link>
          <Link href="/" className={buttonVariants()}>
            自分で操作してみる
          </Link>
        </div>
        <nav aria-label="目次" className="w-full rounded-xl border bg-card p-5">
          <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            {SCREEN_GROUPS.map(({ title, screens }) => (
              <li key={title}>
                <p className="font-semibold">{title}</p>
                <ul className="mt-2 flex flex-col gap-1.5">
                  {screens.map((screen) => (
                    <li key={screen.name}>
                      <a
                        href={`#${screen.name}`}
                        className="text-primary underline-offset-4 hover:underline"
                      >
                        {screen.title}
                      </a>
                    </li>
                  ))}
                </ul>
              </li>
            ))}
          </ul>
        </nav>
      </header>
      <section aria-labelledby="start" className="flex flex-col gap-4">
        <h2 id="start" className="border-b pb-2 text-xl font-semibold">
          はじめに
        </h2>
        <ol className="flex list-decimal flex-col gap-1.5 pl-5 leading-7">
          <li>
            メールアドレスとパスワードでログインする。公開デモでは「デモ用アカウントを入力する」を押すと入力される
          </li>
          <li>メニューから画面を選ぶ。まずは「ホーム」で全体の状況を見る</li>
          <li>終わったら「ログアウト」を押す</li>
        </ol>
        <p className="leading-7">できることは、役割によって違います。</p>
        <dl className="flex flex-col gap-2 rounded-xl border bg-card p-5 leading-7">
          {ROLES.map(({ name, text }) => (
            <div key={name} className="sm:grid sm:grid-cols-[6rem_1fr]">
              <dt className="font-semibold">{name}</dt>
              <dd>{text}</dd>
            </div>
          ))}
        </dl>
      </section>
      {SCREEN_GROUPS.map(({ title, screens }) => (
        <section key={title} aria-label={title} className="flex flex-col gap-8">
          <h2 className="border-b pb-2 text-xl font-semibold">{title}</h2>
          {screens.map((screen) => (
            <article
              key={screen.name}
              id={screen.name}
              className="grid scroll-mt-6 items-start gap-5 lg:grid-cols-2"
            >
              <div className="flex flex-col gap-3">
                <h3 className="text-lg font-semibold">{screen.title}</h3>
                <p className="leading-7">{screen.purpose}</p>
                <ol className="flex list-decimal flex-col gap-1.5 pl-5 leading-7">
                  {screen.steps.map((step) => (
                    <li key={step}>{step}</li>
                  ))}
                </ol>
                {screen.note && (
                  <p className="text-sm leading-6 text-muted-foreground">
                    {screen.note}
                  </p>
                )}
                <p>
                  <Link
                    href={screen.href}
                    className="text-primary underline underline-offset-4"
                  >
                    「{screen.title}」を開く
                  </Link>
                </p>
              </div>
              <a href={`/guide/${screen.name}.jpg`}>
                <Image
                  src={`/guide/${screen.name}.jpg`}
                  alt={`「${screen.title}」の画面。押すと大きく表示`}
                  width={1800}
                  height={1200}
                  unoptimized
                  className="w-full rounded-xl border"
                />
              </a>
            </article>
          ))}
        </section>
      ))}
    </main>
  );
}
