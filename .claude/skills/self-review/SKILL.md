---
name: self-review
description: 機能を「完了」とする前 / PR を出す前に、著者自身が横断的な観点を自己点検するチェックリスト。lint/test では拾えない判断項目（UI/UX・環境差異・DB マイグレーション・認証/PII）を、差分に関係する節だけ確認する。トリガー - self-review, セルフレビュー, 自己点検, 完了前チェック, PR 前チェック
---

# セルフレビュー チェックリスト

機能を仕上げて PR を出す前に、**自分の差分**を横断観点で点検する。狙いは「機能ごとに違って機械化しづらい判断項目」を出し忘れないこと。

## 使い方

- lint / type-check / build / test が機械的に保証する事項は**対象外**（CI と `create-pr` に任せる）。
- **差分に関係する節だけ**見る。全項目を機械的に埋めない。
- 各項目の根拠・実装手段はリンク先の一次情報（rule / skill）を見る（ここでは重複させない）。
- より深いレビューが要るなら `review-detailed`、UI の実機確認は `verify-implementation` へ回す。

## 1. UI / UX（UI 差分があるとき）

- [ ] キーボードで操作が完結し、可視フォーカスリングとアイコンボタンの `aria-label` がある
- [ ] 空 / 読込中 / エラー の各状態に、次の一手（回復導線）がある
- [ ] コピーが具体的で、内部 ID / UUID / ハッシュを露出していない（→ `.claude/rules/error-handling.md`）

## 2. 環境差異

- [ ] 日付 / 時刻は TZ を明示（JST or UTC）し、サーバの TZ 設定に依存していない（→ `.claude/rules/coding-best-practices.md`）
- [ ] import パスの大文字小文字が実ファイルと一致している（Linux の CI / デプロイは case-sensitive）

## 3. データ / DB（スキーマ変更があるとき）

`.claude/rules/database-migrations.md` を参照。

- [ ] schema 変更をマイグレーションに反映し、マイグレーションファイルを PR に同梱した（`db:push` だけで済ませない）
- [ ] 破壊的変更（NOT NULL 追加 / 型変更 / 列削除）で既存データの移行を考えた

## 4. サーバ / セキュリティ

- [ ] handler は `withAuth` / `withOptionalAuth` でラップした（→ `.claude/rules/server-side-boundaries.md`）
- [ ] 外部入力（フォーム / ファイル / 外部 API）を境界で Zod バリデーションした
- [ ] ユーザー向けメッセージ・ログに PII / 内部 ID / トークンを出していない（→ `.claude/rules/error-handling.md`）

## 5. 仕上げ

- [ ] lint / type-check / build / test が緑（`create-pr` が CI 同等を実行する）
- [ ] 不要なデバッグコード・死蔵 UI・コメントアウトを消した
