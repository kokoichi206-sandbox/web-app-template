---
name: triage-improvements
description: self-improvement ラベルの Issue（session-reflect が起票したもの）を 1 件選び、ルール文書・ESLint ルール・skill 修正などの形で仕組み化して PR にする（修正フェーズ）。トリガー - triage-improvements, 自己改善の修正, self-improvement 対応 (issueNumber)
---

# Triage Improvements — 自己改善 Issue の修正フェーズ

`self-improvement` ラベルの Issue（`session-reflect` が起票したもの）を 1 件選び、修正を実装して PR にする。
発見（`session-reflect`）と分離することで、定期実行に乗せても**実装は常に人間レビュー前提の PR**で止まり、勝手に本番へ入らない。

## 入力

- 引数なし: open な `self-improvement` Issue から最も価値の高いものを 1 件選ぶ
- `issueNumber`（任意）: 特定 Issue を処理する

## 手順

### 1. 対象 Issue を選ぶ

```bash
gh issue list --label self-improvement --state open --json number,title,body
```

複数あれば「再発頻度が高く・修正が小さく・回帰リスクが低い」ものを優先。1 回の実行で **1 Issue だけ**扱う。

### 2. 解決方針を決める（ここは判断ポイント）

Issue の学びを、**どの形で仕組み化するか**を選ぶ:

- **`CLAUDE.md` / `.claude/rules/*` への追記**: 実装時に守るルール
- **ESLint カスタムルール**（`create-eslint-rule` skill）: 静的に強制できるもの（最も強い）
- **skill / コマンドの修正**: 進め方そのものの欠陥（例: ある skill の手順抜け）
- **コード修正**: 仕組みでなく実装で直すべきもの

「文書で注意」より「機械で強制」を優先する（ESLint > ルール文書）。ただし過剰なルール化は避け、
本当に再発防止効果があるものだけ採用する。`learn-from-review` の採用基準と同じ。

### 3. 実装する

- 変更は最小限で、Issue の 1 学びに対応する範囲に絞る
- ルール文書追記なら、実例（抽象化済み）と「なぜ」を必ず添える
- ESLint ルールなら `create-eslint-rule` skill に従い、現コードの違反が 0 件であることを確認

### 4. 3 段ゲートで自己検証する（必須）

1. **verify-diff**: 差分が Issue の意図を達成しているか。意図しない変更が混ざっていないか
2. **quality-review**: `.claude/rules/*` に照らして妥当か。ルールの重複・矛盾がないか
3. **publicity-review**: 追記/コミット/PR 本文に顧客名・トークン・個人情報が無いか

いずれかで問題があれば直してからゲートを再通過する。

### 5. PR にする

`create-pr` skill のフローに従う（push → PR 作成 → CI 監視）。
対応 Issue は **PR 本文（body）** に `Closes #<n>` を記載して紐付ける（`Closes` キーワードはタイトルでは認識されない）。

### 6. 終了条件

- open な `self-improvement` が無ければ「対象なし」で終了
- 1 Issue を PR 化したら終了（複数を一度に処理しない）

## 注意

- **自律マージはしない**。PR 作成と CI green の報告まで行い、マージはユーザーの承認を待つ。
- Issue の学びが現行仕様に照らして不要・的外れなら、その旨を Issue にコメントしてクローズしてよい（鵜呑みにしない）。
- 既存の `learn-from-review`（PR 単位）と役割が重なる場合は重複実装しない。
