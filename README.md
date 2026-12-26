# Customer Reliability Platform

顧客のつまずきを根拠つきで見つけ、調査から再発防止までを1本の履歴でつなぐ、CRE（Customer Reliability Engineer）の作業台です。

SaaS事業者のCRE・カスタマーサポート・開発チームが使うことを想定した個人開発のプロジェクトです。扱うデータはすべて架空です。

![顧客の画面。支援が必要な理由が、根拠と一緒に並んでいる](docs/images/customer.png)

> **[公開デモを開く](https://customer-reliability-platform.vercel.app)**（アカウントはログイン画面にあります）。無料の環境に置いているため、しばらく使われていないと、最初の1〜2分は「準備中」と表示されます。そのまま待つと、自動で使えるようになります。

## 解決したい課題

1. **気づくのが遅い**：顧客が困っていても、問い合わせが来るまでわからない
2. **調査が属人化する**：ログ、DB、過去の対応を行き来し、担当が変わると最初からになる
3. **改善につながらない**：同じ問い合わせに答え続け、原因が残る

## できること

| 場面 | 機能 |
|---|---|
| **気づく** | 利用データから、支援が必要な顧客を7種類の条件で見つける。必ず根拠を示し、データが足りなければ「判定不能」と表示する |
| **調べる** | リクエストIDから、起きたことを時間順にたどる。同じエラーの影響を受けた、まだ問い合わせていない顧客も洗い出す |
| **対応する** | 問い合わせの管理、調査の引き継ぎ、失敗した処理の安全な再実行。解決としてよいのは、問い合わせた本人だけ |
| **任せる** | AIが記録を調べ、根拠つきの下書きを作る。送るのは必ず人 |
| **減らす** | 多い問い合わせから改善施策を立て、行った前後の件数を比べる |

![問い合わせの画面。右側に、調べた結果と根拠が出ている（画像はAIを使わないモックの結果）](docs/images/inquiry.png)

## 見どころ

設計で迷った点と、選んだ理由を[ADR](docs/adr/)に残しています。

- **わからないことを、正常とも異常とも言わない**（[ADR 0003](docs/adr/0003-insufficient-data-is-a-result.md)）：データの送信が止まった顧客を「利用が減った」と誤って判定しない。
- **AIに渡す権限を、しくみで絞る**（[ADR 0011](docs/adr/0011-the-agent-proposes-and-people-decide.md)）：道具は読み取り専用で、対象の顧客を引数に持たない。本文にどんな指示が書かれていても、ほかの顧客の記録には届かない。
- **再実行を、二重に動かさない**（[ADR 0010](docs/adr/0010-safe-reruns-and-audit-logs.md)）：同じ失敗は1度だけ再実行でき、結果がわからないときは「わからない」と記録する。
- **ログイン必須が初期設定**（[セキュリティ点検](docs/security.md)）：APIの項目は、書き忘れると公開ではなく非公開になる。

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

### デモ用アカウント（ローカル専用・架空）

パスワードはすべて`demo-password-1234`です。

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

```
apps/api   Rails 8.1（APIモード）/ GraphQL
apps/web   Next.js 16 / TypeScript / Tailwind CSS
docs       設計資料
```

## ドキュメント

- [要件定義](docs/requirements.md)
- [アーキテクチャ・技術選定](docs/architecture.md)
- [デモデータと筋書き・見せ方](docs/demo-scenarios.md)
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
