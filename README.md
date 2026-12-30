# コマリゴト

困っている顧客に早く気づき、原因の調査から再発防止までを1か所で進められるWebサービスです。

SaaSを提供する会社のカスタマーサポート、開発チーム、CRE（Customer Reliability Engineer）が使うことを想定した、個人開発のプロジェクトです。扱うデータはすべて架空です。

[![支援が必要な顧客を一覧から開き、判断の根拠とログインの減少を確かめる操作](docs/images/find.gif)](https://customer-reliability-platform.vercel.app/tour#find)

**[ブラウザで実際に操作してみる（登録不要）](https://customer-reliability-platform.vercel.app)** ・ [動画で機能を見る](https://customer-reliability-platform.vercel.app/tour) ・ [3分で試す手順](#3分で試す手順) ・ [コードの読みどころ](#コードの読みどころ)

## 作った理由

顧客が困っていても、問い合わせが来るまで気づけないことがあります。問い合わせずに離れていく人もいます。困りごとの兆しを利用データから見つけ、こちらから先に動けるしくみを作りたいと考えました。

気づいたあとの調査は、AIに任せられれば速くなります。一方で、間違った回答や情報漏れは、顧客の信頼を損ないます。どこまで任せ、どこから人が判断すべきかを、実際に作って確かめることにしました。

## 解決したい課題

1. **気づくのが遅い**：顧客が困っていても、問い合わせが来るまでわからない
2. **調査が属人化する**：ログ、DB、過去の対応を行き来し、担当が変わると最初からになる
3. **改善につながらない**：同じ問い合わせに答え続け、原因が残る

## できること

手元で動かした画面の録画です。画像を押すと、止めたり戻したりできる[動画のページ](https://customer-reliability-platform.vercel.app/tour)が開きます。

### 気づく

利用データから、支援が必要な顧客を7種類の条件で見つけ、必ず根拠を示します（いちばん上の動画）。データが届いていない顧客は、「減った」と決めつけず「判定不能」と表示します。

[![データが届いていない顧客を探して開くと、「判定不能」と表示される操作](docs/images/unknown.gif)](https://customer-reliability-platform.vercel.app/tour#unknown)

### 調べる

リクエストIDから、起きたことを時間順にたどれます。同じエラーの影響を受けた、まだ問い合わせていない顧客も洗い出します。

[![エラーのまとまりを開き、影響を受けた2社と、問い合わせの有無を確かめる操作](docs/images/impact.gif)](https://customer-reliability-platform.vercel.app/tour#impact)

### AIに任せる

AIが記録を調べ、根拠つきの結果と返信の下書きを作ります。送るのは必ず人です。動画と公開デモのAIは、決まった形で答えるモックです。

[![AIに調べてもらい、結果を確かめ、下書きを入れて、人が回答を送る操作](docs/images/ask-ai.gif)](https://customer-reliability-platform.vercel.app/tour#ask-ai)

### 直す

失敗した処理を、二重に動かないことを確かめてから再実行します。だれが、なぜ行ったかを記録に残します。

[![失敗した処理の記録を開き、理由を書いて再実行し、成功するまでの操作](docs/images/rerun.gif)](https://customer-reliability-platform.vercel.app/tour#rerun)

### 減らす

多い問い合わせから改善施策を立て、行った前後の件数を比べます。効果がなかったときも、そのまま示します。

[![改善施策を開き、行う前と後の問い合わせの件数を比べる操作](docs/images/improve.gif)](https://customer-reliability-platform.vercel.app/tour#improve)

ほかに、問い合わせの管理、調査の引き継ぎ、ナレッジ、検索、役割ごとの権限があります。解決としてよいのは、問い合わせた本人だけです。

## 3分で試す手順

架空の勤怠管理サービス「ひなた勤怠クラウド」の担当者になって、困っている顧客を助けるデモです。

1. **[実際に操作できる公開デモ](https://customer-reliability-platform.vercel.app)を開く。** しばらく使われていないと「準備中です」と出ます。10秒ほど待つと、自動で使えるようになります（無料の環境に置いているため）。
2. **ログインする。** 「デモ用アカウントを入力する」を押してから、「ログイン」を押します。

| 順番 | 開くところ | 見てほしいこと |
|---|---|---|
| ① 気づく | ホームの「支援が必要な顧客」→**コモレビ雑貨店** | ログインの減少と、止まった初期設定が、根拠つきで並ぶ |
| ② 決めつけない | 「顧客」→**オボロヅキ製薬** | データが届いていないので、「利用が減った」ではなく「判定不能」と出る |
| ③ 調べる | 「問い合わせ」→**従業員のCSVを取り込めない**→「AIに調べてもらう」 | 原因の手がかりと根拠が出る。相手に送るのは必ず人 |
| ④ 直す | 「問い合わせ」→**月次の締めが終わらない**→右下の「リクエストID」 | 前回の失敗と結果を確かめてから、理由を書いて再実行する |
| ⑤ 減らす | 「改善」 | 施策の前後で件数を比べる。効果がなかった例も、そのまま見せる |

公開デモのAIは、費用がかからないモック（決まった形で答える仮のもの）です。書いた内容はほかの人にも見え、毎日4時に元へ戻ります。先に見た人の操作で、③の結果がもう出ていたり、④の再実行が済んでいたりすることがあります。役割ごとのアカウントは[デモ用アカウント](#デモ用アカウント架空)、データの筋書きは[デモデータ](docs/demo-scenarios.md)にあります。

## 見どころ

設計で迷った点と、選んだ理由を[ADR](docs/adr/)に残しています。

- **わからないことを、正常とも異常とも言わない**（[ADR 0003](docs/adr/0003-insufficient-data-is-a-result.md)）：データの送信が止まった顧客を「利用が減った」と誤って判定しない。
- **AIに渡す権限を、しくみで絞る**（[ADR 0011](docs/adr/0011-the-agent-proposes-and-people-decide.md)）：道具は読み取り専用で、対象の顧客を引数に持たない。本文にどんな指示が書かれていても、ほかの顧客の記録には届かない。
- **再実行を、二重に動かさない**（[ADR 0010](docs/adr/0010-safe-reruns-and-audit-logs.md)）：同じ失敗は1度だけ再実行でき、結果がわからないときは「わからない」と記録する。
- **ログイン必須が初期設定**（[セキュリティ点検](docs/security.md)）：APIの項目は、書き忘れると公開ではなく非公開になる。

## コードの読みどころ

| 知りたいこと | 開くファイル |
|---|---|
| 困っている顧客の見つけ方と「判定不能」 | [detection/checks.rb](apps/api/app/models/detection/checks.rb) |
| AIに渡す権限の絞り方と、根拠の照合 | [inquiry_agent.rb](apps/api/app/models/inquiry_agent.rb) |
| 役割ごとの権限と、最後の管理者を守る処理 | [membership.rb](apps/api/app/models/membership.rb) |
| ログイン必須を初期設定にするしくみ | [base_object.rb](apps/api/app/graphql/types/base_object.rb) |
| 使う人の流れに沿ったテスト | [apps/web/e2e](apps/web/e2e) |

全体の構成は[アーキテクチャ](docs/architecture.md)、決めた理由は[ADR](docs/adr/)にあります。

## 確かめたことと、まだのこと

- 業務ルールのテスト約230件と、ブラウザで通しに操作するテスト14件を、CIで毎回実行している。
- 約25万件のイベントで、検索を331msから31msに縮めた（[性能](docs/performance.md)）。
- AIは、Geminiの無料枠で評価の途中。**正解率はまだ言えない**（[評価](docs/evaluation.md)）。
- **実際の利用者はまだいない。** 課題を見つける条件の妥当性や、問い合わせを減らす効果は確かめていない。
- 残っている課題は[進捗](docs/progress.md)と[セキュリティ点検](docs/security.md)にまとめている。

## 今後の改善方針

1. AIの評価を最後まで測り、苦手な種類の問い合わせを特定する
2. 使ってくれる人に試してもらい、課題を見つける条件を実際のデータで見直す
3. メール送信を加え、招待、パスワードの再設定、問い合わせた人への通知を作る

## 起動方法

### Docker Composeですべて動かす

```bash
docker compose up
```

### 手元で直接動かす

必要なもの：Ruby（[apps/api/.ruby-version](apps/api/.ruby-version)）、Node.js 22以上、pnpm、PostgreSQL 16またはDocker

```bash
bin/setup
```

```bash
bin/dev
```

どちらも http://localhost:3000 で開きます。APIは http://localhost:3001 です。

### デモ用アカウント（架空）

公開デモと手元の環境で共通です。パスワードはすべて`demo-password-1234`です。

| メールアドレス | 組織 | 役割 |
|---|---|---|
| `admin@hinata.example` | ひなた勤怠クラウド | 管理者 |
| `cre@hinata.example` | ひなた勤怠クラウド | CRE |
| `cs@hinata.example` | ひなた勤怠クラウド | CS |
| `viewer@hinata.example` | ひなた勤怠クラウド | 閲覧者 |
| `admin@minamo.example` | みなも請求サービス | 管理者 |

2つの組織でログインし直すと、互いのメンバーが見えないことを確認できます。

## 開発コマンド

| コマンド | 内容 |
|---|---|
| `bin/setup` | 依存関係とデータベースの準備。何度実行しても安全 |
| `bin/dev` | APIとWebの起動 |
| `bin/check` | CIと同じ検査（`bin/check api`、`bin/check web`で片方だけ） |
| `bin/e2e` | ブラウザで画面を通しで操作するテスト（専用のDBとポートを使う） |
| `bin/codegen` | GraphQLスキーマとTypeScriptの型を再生成 |

## 構成

```mermaid
flowchart LR
  user[使う人] --> web
  service[顧客が使うサービス] -->|利用データ| api
  web["apps/web<br>Next.js 16 / TypeScript / Tailwind CSS"] -->|GraphQL| api["apps/api<br>Rails 8.1"]
  api --> db[(PostgreSQL)]
  api -.-> ai[Gemini API]
```

公開デモは、画面とAPIをVercel、データベースをNeonに置いています。APIは画面のサーバーからだけ届き、AIはモックです（[ADR 0014](docs/adr/0014-the-api-on-vercel-too.md)）。

テストはRSpec、Vitest、Playwrightで、GitHub Actionsが毎回実行します。設計資料は`docs`にあります。

## ドキュメント

- [要件定義](docs/requirements.md)
- [アーキテクチャ・技術選定](docs/architecture.md)
- [デモデータと筋書き](docs/demo-scenarios.md)
- [データ取り込みAPI](docs/ingestion-api.md)
- [指標定義](docs/metrics.md)
- [AI評価・検証結果](docs/evaluation.md)
- [AIの接続と、費用を防ぐしくみ](docs/ai-setup.md)
- [セキュリティ点検](docs/security.md)
- [性能](docs/performance.md)
- [公開の手順](docs/deployment.md)
- [設計上の意思決定（ADR）](docs/adr/)
- [進捗](docs/progress.md)
- [記事の下書き](docs/article-draft.md)
