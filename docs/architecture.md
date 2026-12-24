# アーキテクチャ

図にあるものは、すべて実装しています。観測対象のサービスだけは、架空のデータを作るシミュレーターです。進み具合は[progress.md](progress.md)にあります。

## 全体構成

```mermaid
flowchart TB
  target["観測対象サービス<br/>（架空SaaSのシミュレーター）"]
  user["CS / CRE / PdM"]
  requester["問い合わせ者"]
  subgraph web["apps/web（Next.js）"]
    admin["管理画面"]
    portal["問い合わせ者画面"]
  end
  subgraph api["apps/api（Rails）"]
    ingest["取り込みAPI（REST）"]
    gql["GraphQL API"]
    domain["検知・調査・操作・改善"]
    agent["AIエージェント"]
    gateway["AIゲートウェイ<br/>予算・キャッシュ・記録"]
  end
  db[("PostgreSQL")]
  llm["Mock / Gemini API"]

  target -- "APIキー" --> ingest
  user --> admin --> gql
  requester --> portal --> gql
  gql --> domain --> db
  ingest --> db
  domain --> agent -- "読み取り専用ツール" --> domain
  agent --> gateway --> llm
```

機能ごとの設計は、次の文書にあります。

| 機能 | 文書 |
|---|---|
| ログインと組織の分離 | [ADR 0002](adr/0002-tenant-isolation.md)、[0004](adr/0004-session-token-behind-next.md) |
| データの取り込みと日次集計 | [取り込みAPI](ingestion-api.md)、[ADR 0005](adr/0005-idempotent-ingestion.md)、[0006](adr/0006-daily-usage-recounted-on-arrival.md) |
| 課題の検知と指標 | [ADR 0003](adr/0003-insufficient-data-is-a-result.md)、[0008](adr/0008-rule-based-issue-detection.md)、[指標](metrics.md) |
| 問い合わせと調査 | [ADR 0007](adr/0007-requester-page-by-signed-link.md)、[0009](adr/0009-investigation-entries-are-append-only.md)、[0012](adr/0012-erasing-text-from-permanent-records.md) |
| 再実行と監査ログ | [ADR 0010](adr/0010-safe-reruns-and-audit-logs.md) |
| AIの調査と評価 | [ADR 0011](adr/0011-the-agent-proposes-and-people-decide.md)、[評価](evaluation.md)、[費用](ai-setup.md) |
| 公開 | [セキュリティ](security.md)、[性能](performance.md)、[手順](deployment.md) |

## 用語

- **利用組織（Organization）**：このプラットフォームを使う企業。
- **顧客企業（CustomerAccount）**：利用組織が観測・支援する相手。このプラットフォームにはログインしない。

## データモデル

```mermaid
erDiagram
  organizations ||--o{ memberships : ""
  users ||--o{ memberships : ""
  memberships ||--o{ sessions : ""
  organizations ||--o{ customer_accounts : "観測する"
  organizations ||--o{ data_sources : ""
  data_sources ||--o{ ingestion_batches : "送信"
  data_sources ||--o{ events : ""
  ingestion_batches ||--o{ events : "記録"
  customer_accounts ||--o{ events : ""
  customer_accounts ||--o{ customer_sources : ""
  data_sources ||--o{ customer_sources : "報告する"
  customer_accounts ||--o{ daily_usages : "日ごとの集計"
  customer_accounts ||--o{ inquiries : ""
  customer_accounts ||--o{ issues : ""
  customer_accounts ||--o{ investigations : ""
  inquiries |o--o| investigations : ""
  memberships |o--o{ investigations : "担当"
  investigations ||--o{ investigation_entries : ""
  organizations ||--o{ improvements : ""
  organizations ||--o{ evaluation_outcomes : ""
  inquiries ||--o{ agent_runs : "AIの調査"
  events ||--o| job_reruns : "再実行"
  organizations ||--o{ audit_logs : ""
  investigations |o--o{ articles : "もとになった調査"
  memberships |o--o{ issues : "担当"
  memberships |o--o{ inquiries : "担当"
  inquiries ||--o{ inquiry_messages : ""

  customer_accounts {
    string external_id "送信側の顧客番号"
    string_array features "契約に含まれる機能"
    jsonb settings
    datetime source_updated_at "送信側の更新日時"
  }
  data_sources {
    string key_digest "APIキーのハッシュ"
    datetime last_received_at "最後に受信した日時"
    integer expected_interval_minutes "想定受信間隔"
    datetime revoked_at
  }
  ingestion_batches {
    integer accepted_count
    integer unchanged_count
    integer rejected_count
    jsonb rejections "拒否した位置と理由"
  }
  events {
    string external_id "取得元ごとに一意"
    string kind
    string request_id "処理の追跡用"
    jsonb details
    datetime occurred_at "発生日時"
    datetime received_at "受信日時"
  }
  investigations {
    string request_id
    text cause "原因"
    text remedy "行った対応"
    text prevention "再発を防ぐ案"
    datetime concluded_at
  }
  job_reruns {
    bigint event_id UK "失敗の記録。1つにつき1回"
    string status
    text reason
    bigint result_event_id "再実行の結果"
  }
  audit_logs {
    string action
    jsonb details "自由に書いた文章は含まない"
    bigint membership_id "システムなら空"
  }
  agent_runs {
    string status
    string action "答える／聞き返す／担当者へ"
    text reply "下書き"
    jsonb sources "見た記録と照合済み"
    string prompt_version
  }
  improvements {
    string status
    string category "減らしたい問い合わせ"
    date done_on "この日の前後を比べる"
  }
  evaluation_outcomes {
    string model
    string prompt_version
    string case_id
    boolean action_passed
  }
  articles {
    string audience "社内だけ／顧客に伝えてよい"
    string category
    text body
    datetime published_at "下書きは空"
  }
  investigation_entries {
    string kind "事実／仮説／確認／引き継ぎ／結論／再開"
    text body "追加のみ"
  }
  issues {
    string kind "7種類。終わっていないものは顧客・種類ごとに1つ"
    string status "未対応／対応中／対応済み／対応不要／自然に解消"
    jsonb facts "根拠"
    text outcome "対応の結果"
    datetime last_found_at
    datetime cleared_at "当てはまらなくなった日時"
  }
  inquiries {
    string category "8種類"
    string status "未対応→対応中→確認待ち→解決／対応終了"
    datetime first_replied_at
    datetime resolved_at "問い合わせ者が確認した日時"
    datetime reopened_at
  }
  inquiry_messages {
    string author_kind "問い合わせ者／担当者"
    boolean internal "社内メモか"
    text body
  }
  daily_usages {
    date date "日本時間の日付"
    integer login_count
    integer active_user_count
    string_array used_features
    integer api_failure_count "APIの5xx"
    integer batch_failure_count
  }
```

業務データの表は、すべて`organization_id`を持ちます（[ADR 0002](adr/0002-tenant-isolation.md)）。

## 権限

| 役割 | できること |
|---|---|
| 閲覧者 | 閲覧のみ |
| CS | 問い合わせと課題への対応、調査、記事の作成 |
| CRE | 技術調査と、失敗したバッチの再実行などの運用操作 |
| 管理者 | メンバーの役割変更と利用停止、誤って書いた内容の削除、操作の記録の閲覧を含むすべて |

役割と操作の対応は`apps/api/app/models/membership.rb`の`PERMISSIONS`にまとめます。操作ごとの権限は、機能の追加と同時に定義します。画面でボタンを隠すのは使いやすさのためで、許可の判断は必ずAPIが行います。

## 技術選定

| 技術 | 採用理由 | トレードオフ |
|---|---|---|
| Rails 8.1（API） | 業務ルールと状態遷移を簡潔に書ける | 型が弱い。GraphQLスキーマとテストで補う |
| Next.js 16 / TypeScript | GraphQLスキーマから型を生成し、APIとのずれを検出できる | 2つのアプリの運用が必要 |
| GraphQL（管理画面） | 顧客詳細のように関連データが多い画面で、必要な項目だけ取れる | N+1と重いクエリの対策が必要。深さと複雑さに上限を設定済み |
| REST（取り込み） | 大量送信と再送が単純になる | APIの形式が2種類になる |
| PostgreSQL 16 | 整合性・集計・検索・ジョブキューを1つで賄える | イベントが大規模になれば分割や専用DBが必要 |
| shadcn/ui | 部品のコードを自分のリポジトリに持ち、自由に直せる | 更新は手作業。公式のGitHubから`src/components/ui`へ取り込み、`cn`の参照先だけを変えている |
| Recharts | Reactの部品としてグラフを書ける | 読み上げに弱いため、必ず表でも見られるようにする |
| RSpec / Vitest | 業務ルールと画面の状態を分けて検証する | 画面を通した確認にはE2E（Playwright）が別に必要 |

Rubyは3.4.13を使います。環境に入っていた3.3.6は、CVE-2026-132825（3.3.14 / 3.4.13 / 4.0.10で修正）の対象でした。

## WebとAPIの型の同期

`bin/codegen`が、Railsのコードから`apps/api/schema.graphql`を、そこから`apps/web/src/gql/`を生成します。どちらもコミットし、`bin/check`が最新かどうかを検査します。

## 障害時の表示方針

わからないことを「正常」や「異常」と表示しません。APIに接続できないときは、古い情報や0件の一覧を出さず、「現在の状態を確認できません」と表示して再読み込みを促します。顧客の状態にも同じ考え方を使います（[ADR 0003](adr/0003-insufficient-data-is-a-result.md)）。

## 参考にした考え方

| 参考 | 取り入れたこと |
|---|---|
| [SmartHR：Customer Observability](https://tech.smarthr.jp/entry/2026/04/13/094613) | ヘルススコアを出すのではなく、その構成要素を誰でも確認できるようにする。問い合わせをしない顧客が多数派である前提で、問い合わせ以外の兆候も見る |
| [SmartHR：DESK AIエージェント](https://tech.smarthr.jp/entry/2026/08/21/155452) | 回答数ではなく「人の介在なしで解決した割合」を見る。評価は採点ではなく、次に何を作るかを決めるために行う。対応範囲は、過去事例とヘルプで答えられるもの、追加質問が必要なもの、顧客ごとの調査が必要なものの順に広げる |
| [アンドパッド：CREの業務内容](https://tech.andpad.co.jp/entry/2024/12/20/100000) | 解決の速さと別に、最初の回答までの速さを測る。再発防止策は完了まで追跡する |
| [アンドパッド：データ修正の効率化](https://tech.andpad.co.jp/entry/2025/10/06/100000) | 頻度の高い操作から管理画面に載せ、開発チームへの依頼待ちをなくす |
| [LINEヤフー：ソーシャルコマースCRE](https://note.com/lycorp_recruit/n/n1feaa396c4a5) | 不具合とわかったら、同じ影響を受けた他の顧客を洗い出す。技術的な内容を、誰が読んでもわかる言葉にする |
