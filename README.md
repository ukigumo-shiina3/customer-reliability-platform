# Customer Reliability Platform

顧客のつまずきを根拠つきで見つけ、調査から再発防止までを1本の履歴でつなぐ、CRE（Customer Reliability Engineer）の作業台です。

SaaS事業者のCRE・カスタマーサポート・開発チームが使うことを想定した個人開発のプロジェクトです。扱うデータはすべて架空です。

> **開発中です。** 現在動くのは、ログイン、役割による権限制御、メンバー管理、外部サービスからのデータ取り込みAPI、顧客の一覧と詳細、問い合わせの対応、支援が必要な顧客の検知、全体の指標をまとめたダッシュボード、記録の検索とリクエストの追跡、同じエラーの影響を受けた顧客の洗い出し、調査の記録と引き継ぎ、ナレッジ、失敗したバッチの再実行、操作の記録、AIによる問い合わせの調査と下書き（既定は、AIを使わないモック。[Geminiにつなぐ方法](docs/ai-setup.md)）、AIの評価、改善施策とその前後の比較です。進み具合は[docs/progress.md](docs/progress.md)にあります。

## 解決したい課題

1. **気づくのが遅い**：顧客が困っていても、問い合わせが来るまでわからない
2. **調査が属人化する**：ログ、DB、過去の対応を行き来し、担当が変わると最初からになる
3. **改善につながらない**：同じ問い合わせに答え続け、原因が残る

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
- [デモデータと筋書き](docs/demo-scenarios.md)
- [データ取り込みAPI](docs/ingestion-api.md)
- [指標定義](docs/metrics.md)
- [AI評価・検証結果](docs/evaluation.md)
- [セキュリティ点検](docs/security.md)
- [性能](docs/performance.md)
- [公開の手順](docs/deployment.md)
- [設計上の意思決定（ADR）](docs/adr/)
- [進捗](docs/progress.md)
