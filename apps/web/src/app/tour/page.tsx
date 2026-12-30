import type { Metadata } from "next";
import Link from "next/link";
import { buttonVariants } from "@/components/ui/button";

export const metadata: Metadata = { title: "動画で見る" };

// The README links to each video by its name, so changing one breaks those links.
const STORY = [
  {
    name: "find",
    title: "1. 気づく",
    text: "支援が必要な顧客の一覧から、月次の締め処理が失敗したままの「イロドリ物流」を見つけます。",
  },
  {
    name: "receive",
    title: "2. 受け付ける",
    text: "その顧客から届いた問い合わせを登録します。エラー画面の番号があれば、調査につながります。",
  },
  {
    name: "investigate",
    title: "3. 調べる",
    text: "AIが記録を調べ、根拠つきの結果を出します。根拠の記録を開くと、起きたことが時間順にわかります。動画のAIは、決まった形で答えるモックです。",
  },
  {
    name: "rerun",
    title: "4. 直す",
    text: "二重に処理しないことを確かめ、理由を書いて再実行します。だれが、なぜ行ったかも残ります。",
  },
  {
    name: "resolve",
    title: "5. 回答して、解決を確かめる",
    text: "回答は、本人専用のページに届きます。「解決」とするのは、問い合わせた本人です。",
  },
  {
    name: "improve",
    title: "6. 減らす",
    text: "同じことが起きないように改善施策を立てます。行ったあとは、前後の件数を比べます。",
  },
];

const MORE = [
  {
    name: "unknown",
    title: "データが無ければ「判定不能」",
    text: "データが届いていない顧客を、「利用が減った」と決めつけません。届いていない期間は、0回と区別して示します。",
  },
  {
    name: "impact",
    title: "同じエラーの影響を受けた顧客",
    text: "同じ内容のエラーをまとめ、まだ問い合わせていない顧客も洗い出します。",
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
        <div className="flex flex-wrap gap-3">
          <Link
            href="/guide"
            className={buttonVariants({ variant: "outline" })}
          >
            操作マニュアルを見る
          </Link>
          <Link href="/login" className={buttonVariants()}>
            自分で操作してみる
          </Link>
        </div>
      </header>
      <Video
        name="story"
        title="最初から最後まで通して見る（約2分）"
        text="1社の困りごとに気づいてから、解決し、再発を防ぐまでの流れです。下の6本を続けたものです。"
      />
      {STORY.map((video) => (
        <Video key={video.name} {...video} />
      ))}
      <h2 className="border-b pb-2 text-xl font-semibold">ほかの見どころ</h2>
      {MORE.map((video) => (
        <Video key={video.name} {...video} />
      ))}
    </main>
  );
}

function Video({
  name,
  title,
  text,
}: {
  name: string;
  title: string;
  text: string;
}) {
  return (
    <section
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
  );
}
