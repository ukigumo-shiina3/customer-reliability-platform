# データ取り込みAPI

観測対象のサービスから、顧客の情報と出来事（イベント）を受け取るAPIです。設計の理由は[ADR 0005](adr/0005-idempotent-ingestion.md)にあります。

## 試す

`bin/dev`でAPIを起動してから実行します。キーはローカル専用です。

顧客を登録します。

```bash
curl -sS http://localhost:3001/ingest/v1/customers \
  -H "Authorization: Bearer crp_ingest_local_demo_key" \
  -H "Content-Type: application/json" \
  -d '{"customers":[{"id":"cust-001","name":"あおぞら商店（架空）","plan":"standard","contract_started_on":"2026-04-01","features":["attendance","csv_import"],"settings":{"csv_encoding":"UTF-8"},"updated_at":"2026-04-01T09:00:00+09:00"}]}'
```

その顧客のイベントを送ります。もう一度実行すると、`accepted`が0、`unchanged`が1になります。

```bash
curl -sS http://localhost:3001/ingest/v1/events \
  -H "Authorization: Bearer crp_ingest_local_demo_key" \
  -H "Content-Type: application/json" \
  -d '{"events":[{"id":"evt-001","type":"login","customer_id":"cust-001","occurred_at":"2026-04-02T09:00:00+09:00","details":{"user_id":"u-1"}}]}'
```

## 送信側の決まり

1. **顧客を先に送る。** 未登録の顧客のイベントは`unknown_customer`で拒否する。登録後に同じイベントを送り直せばよい。
2. **イベントには一意の`id`を付け、送り直すときも変えない。** 応答を受け取れなかったら、同じ内容をそのまま送り直してよい。
3. **`rejected`を必ず確認する。** 一部が拒否されても、応答は200になる。
4. **送るものがなくても、空の一覧を定期的に送る。** 「何も起きていない」と「送信が止まっている」を区別するため。間隔はデータ取得元ごとに決め（初期値60分）、2倍を過ぎると「遅延」、4倍で「停止」と判定する。
5. **氏名・メールアドレス・パスワードなどを送らない。** `user_id`には、個人を特定できない番号を使う。エラーの`message`や`context`にも含めない。

上限：1回500件、1MBまで。

## 応答

```json
{
  "received": 3,
  "accepted": 1,
  "unchanged": 1,
  "rejected": [
    { "index": 2, "id": "evt-003", "code": "unknown_customer", "message": "send this customer first, then resend the event" }
  ]
}
```

- `accepted`：新しく記録した、または更新した件数
- `unchanged`：受け取り済みで、何も変えなかった件数
- `rejected`：記録しなかったもの。`index`は送った一覧での位置（0から）

| `code` | 意味 | 対応 |
|---|---|---|
| `invalid` | 項目の不足、余分な項目、形式の誤り | 内容を直して送る |
| `unknown_customer` | 顧客が未登録 | 顧客を送ってから、同じイベントを送り直す |
| `id_conflict` | 同じ`id`で内容の違うイベントがある | 送信側の`id`の付け方を直す。先に届いた方を残している |

| HTTPステータス | 意味 | 送り直してよいか |
|---|---|---|
| 200 | 処理した | `rejected`だけ、直してから |
| 400 / 413 | 本文を読めない、または大きすぎる。何も記録していない | 直してから |
| 429 | 1つのAPIキーにつき、1分間に120回を超えた。何も記録していない | `Retry-After`の秒数だけ待ってから |
| 401 | APIキーが無効 | キーを直してから |
| 5xx、応答なし | 記録できたかわからない | そのまま送り直す |

## 顧客：`POST /ingest/v1/customers`

顧客の**現在の状態すべて**を送ります。省略した任意項目は空になります。

| 項目 | 必須 | 内容 |
|---|---|---|
| `id` | ○ | 送信側での顧客番号 |
| `name` | ○ | 企業名 |
| `updated_at` | ○ | 送信側で最後に更新した日時。記録済みより新しいときだけ反映する |
| `plan` | | 契約プラン |
| `contract_started_on` | | 契約開始日（`2026-04-01`） |
| `features` | | 契約に含まれる機能の一覧 |
| `settings` | | 設定。1階層のキーと値で、最大30個 |

## イベント：`POST /ingest/v1/events`

| 項目 | 必須 | 内容 |
|---|---|---|
| `id` | ○ | イベントの一意な番号 |
| `type` | ○ | 下の表の種類 |
| `customer_id` | ○ | 顧客の`id` |
| `occurred_at` | ○ | 発生日時。時差つきのISO 8601（`+09:00`または`Z`） |
| `request_id` | | 1つの処理を追跡するための番号。同じ処理から生じたイベントに、同じ値を付ける |
| `details` | ○ | 種類ごとの内容 |

| `type` | `details`（太字は必須） |
|---|---|
| `login` | **`user_id`** |
| `feature_used` | **`feature`**、`user_id` |
| `onboarding_step_completed` | **`step`** |
| `api_request` | **`method`**、**`path`**、**`status`**、`duration_ms` |
| `error` | **`error_class`**、**`message`**、`context`（1階層のキーと値） |
| `batch_finished` | **`job_name`**、**`run_id`**、**`status`**（`succeeded` / `failed`）、`processed_count`、`failed_count`、`error_class`、`message`、`retry_of_run_id` |
