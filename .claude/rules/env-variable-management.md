---
paths:
  - src/shared/env/**
  - .env.example
---

# env スキーマと .env.example の同期ルール

## 目的

`src/shared/env/` 配下の env スキーマに変数を追加・削除したら、`.env.example` も必ず同じ PR で同期する。

スキーマだけ更新して example を放置すると、新規 clone 環境やデプロイ時に「その変数が必要だと知らない」状態になり、起動時に Zod の parse で落ちる。

## ルール

- スキーマに変数を**追加**したら、`.env.example` に同名のエントリをプレースホルダ値（`your-api-key` 等）付きで追加する
- スキーマから変数を**削除**したら、`.env.example` からも削除する
- 実際のシークレット値は `.env.example` に書かない
- バリデーション方針（必須変数は `.min(1)` で空文字列を拒否する等）は [coding-best-practices.md](coding-best-practices.md) を参照

## セルフチェック

env 系のファイルを触った PR では、diff に `src/shared/env/*` と `.env.example` の**両方**が含まれているかを確認する。片方しか無い場合は同期漏れを疑う。
