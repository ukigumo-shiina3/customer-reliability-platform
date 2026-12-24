# Geminiにつなぐ

何も設定しなければモックが答え、外部には何も送りません。つなぐと、問い合わせと、AIが調べた記録がGoogleに送られます。

## 無料枠の条件（2026年12月24日に確認）

- `gemini-4-hydrogen`と`gemini-helium`は、入力も出力も無料枠で使える（[料金](https://aistudio.google.com/docs/pricing)）。このアプリは、この2つ以外を受け付けない。
- 回数の上限は、プロジェクトごとに決まる。自分の上限は[AI Studio](https://aistudio.google.com/rate-limit)で見られる。1日の上限は太平洋時間の0時に戻る（[上限](https://aistudio.google.com/docs/rate-limits)）。
- 無料枠に送った内容は、Googleの製品の改善に使われ、人が読むことがある。個人の情報や秘密は送ってはいけない（[規約](https://aistudio.google.com/docs/terms)）。

そのため、外部のAIを使えるのは、架空のデータだけを持つ組織（`organizations.fictional_data`）に限っています。デモの組織には付いています。

## 手順

1. [Google AI Studio](https://aistudio.google.com/api-keys)でAPIキーを作る。**課金は設定しない。** 課金アカウントを紐づけたプロジェクトのキーでは、同じモデルでも料金がかかる。アプリからは見分けられない。
2. APIを動かす環境に、次の環境変数を設定する。キーは、リポジトリにも画面側（`apps/web`）にも置かない。

| 環境変数 | 値 |
|---|---|
| `AI_PROVIDER` | `gemini` |
| `GEMINI_API_KEY` | 作ったキー |
| `AI_MODEL` | 省略すると`gemini-4-hydrogen` |

公開デモでは設定しません。誰でも、無料枠を使い切れてしまうためです。
