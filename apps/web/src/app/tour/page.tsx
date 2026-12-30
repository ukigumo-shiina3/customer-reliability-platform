import type { Metadata } from "next";
import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";

export const metadata: Metadata = { title: "動画で見る" };

// The README links to each video by its name, so changing one breaks those links.
const VIDEOS = [
  {
    name: "find",
    title: "気づく：支援が必要な顧客を見つける",
    text: "支援が必要な顧客を一覧から開き、判断の根拠と、ログインの減少を確かめます。",
  },
  {
    name: "unknown",
    title: "決めつけない：データが無ければ「判定不能」",
    text: "データが届いていない顧客を、「利用が減った」と決めつけません。届いていない期間は、0回と区別して示します。",
  },
  {
    name: "impact",
    title: "調べる：同じエラーの影響を受けた顧客",
    text: "同じ内容のエラーをまとめ、まだ問い合わせていない顧客も洗い出します。",
  },
  {
    name: "ask-ai",
    title: "AIに任せる：調査と、返信の下書き",
    text: "AIが記録を調べ、根拠つきの結果と下書きを作ります。確かめて送るのは、必ず人です。動画のAIは、決まった形で答えるモックです。",
  },
  {
    name: "rerun",
    title: "直す：失敗した処理の再実行",
    text: "二重に処理しないことを確かめ、理由を書いて再実行します。だれが、なぜ行ったかも残ります。",
  },
  {
    name: "improve",
    title: "減らす：改善施策の前後を比べる",
    text: "施策の前と後で、問い合わせの件数を比べます。効果がなければ、そのまま示します。",
  },
];

/** Recordings of the main features. Needs neither a login nor the API. */
export default function TourPage() {
  return (
    <main className="mx-auto flex max-w-5xl flex-col gap-10 px-4 py-10">
      <header className="flex flex-col items-start gap-3">
        <p className="text-sm text-slate-600">コマリゴト</p>
        <h1 className="text-2xl font-semibold">動画で見る主な機能</h1>
        <p className="leading-7 text-muted-foreground">
          再生ボタンを押すと始まります。途中で止めたり、戻したり、全画面で見たりできます。音声はありません。データはすべて架空です。
        </p>
        <Link href="/login" className={buttonVariants()}>
          自分で操作してみる
        </Link>
      </header>
      {VIDEOS.map(({ name, title, text }) => (
        <section
          key={name}
          id={name}
          aria-labelledby={`${name}-title`}
          className="flex scroll-mt-6 flex-col gap-3"
        >
          <h2 id={`${name}-title`} className="text-lg font-semibold">
            {title}
          </h2>
          <p className="leading-7">{text}</p>
          <video
            controls
            muted
            playsInline
            preload="none"
            poster={`/tour/${name}.jpg`}
            aria-labelledby={`${name}-title`}
            className="aspect-[1200/780] w-full rounded-xl border bg-card"
          >
            <source src={`/tour/${name}.mp4`} type="video/mp4" />
          </video>
        </section>
      ))}
    </main>
  );
}
