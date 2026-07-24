---
name: session-reflect
description: 直近の作業セッションの会話履歴から「同じ失敗を繰り返さないための汎用的な改善」を抽出し、self-improvement ラベルの GitHub Issue に起票する（発見フェーズ）。修正は triage-improvements が行う。トリガー - session-reflect, セッション振り返り, 自己改善 (sessionId)
---

# Session Reflect — セッション会話履歴からの自己改善（発見フェーズ）

直近の作業セッションの会話履歴を読み、「同じ失敗を繰り返さないための汎用的な改善」を抽出して
GitHub Issue（ラベル `self-improvement`）に起票する。`learn-from-review`（PR レビュー指摘から学習）
の**セッション版**で、レビュー bot だけでなく**ユーザーの修正指示・繰り返し・ループ**も拾う。

実際の修正は別 skill [`triage-improvements`](../triage-improvements/SKILL.md) が Issue を読んで行う。
発見（この skill）と修正（triage）を分離することで、起票だけを自動化し、実装は人間レビュー前提の独立フローに乗せられる。

## 入力

- 引数なし: 現在のセッションの会話履歴を対象にする
- `sessionId`（任意）: 特定セッションの jsonl を対象にする

## 手順

### 1. 会話履歴を読む

セッションログは `$HOME/.claude/projects/<projectKey>/<sessionId>.jsonl` にある（1 行 1 イベントの JSON Lines）。
`<projectKey>` は Claude Code がプロジェクトの絶対パスの `/` を `-` に置換して作るキーなので、
**ハードコードせず `pwd` から動的に解決する**:

```bash
PROJECT_KEY=$(pwd | sed 's|/|-|g')
PROJECT_DIR="$HOME/.claude/projects/${PROJECT_KEY}"
LATEST=$(ls -t "${PROJECT_DIR}"/*.jsonl 2>/dev/null | head -1)
# jsonl が 1 件も無ければ対象なしで終了する（無理に起票しない）
[ -z "$LATEST" ] && echo "対象セッションなし" && exit 0
```

引数省略時は、最終更新が最も新しい jsonl（上記 `$LATEST`）を対象にする。

`type` が `user` / `assistant` のメッセージ本文を時系列で読み、下記「失敗信号」を探す。
（jsonl は大きいことがあるので、`grep`/`jq` で user メッセージや特定語を絞ってから該当箇所を読む。）

### 2. 失敗信号を抽出する

以下のシグナルを「同じことを繰り返さないための学び」として拾う:

- **ユーザーの修正指示・否定**: 「違う」「実態と違う」「それじゃない」「よく調べて」等、こちらの出力を正された箇所
- **前言撤回・訂正**: こちらが「やります」と言った後に設計上できない/危険と判明して撤回した箇所
- **同一指摘の繰り返し**: ユーザーが同じ注意を 2 回以上した（1 回で直っていない）
- **ループ・空振り**: 同じコマンド/アプローチを繰り返して進まなかった箇所
- **レビュー bot 指摘**: その回で claude-review / CodeRabbit が出した指摘（`learn-from-review` と重複する場合はそちらに委ねる）
- **手戻りの大きかった調査**: 思い込みで進めて後から実態確認でやり直した箇所

### 3. 汎用性でフィルタする（`learn-from-review` と同基準）

Issue 化するのは**全て**満たすものだけ:

1. **汎用性**: 他の作業でも適用できる一般的な学び（特定ファイル限定の話は除外）
2. **反省的**: 実装詳細ではなく「考え方・進め方」の改善
3. **再発防止効果**: 同種のミスを防ぐ効果が明確

除外: 単発の typo、特定実装限定、既に `CLAUDE.md` / `.claude/rules/*` / ESLint でカバー済みのもの。

### 4. 重複チェック

`CLAUDE.md`・`.claude/rules/*`・既存の open Issue（`self-improvement`）を確認し、既出の学びは起票しない。

### 5. publicity-review（情報漏洩チェック）— 必須

Issue 本文に以下を**絶対に含めない**:

- 顧客名・組織名・アカウント名
- トークン・API キー・シークレット・DB 接続文字列
- ユーザーの個人情報・メールアドレス

具体例が必要なときは抽象化する（「ある実アカウント」「dev DB の本人トークン」等）。

### 6. 起票する

採用した学びごとに 1 Issue を作る（小さく分ける）:

```bash
gh issue create --label "self-improvement" \
  --title "<再発防止の要点（一般化した表現）>" \
  --body "<状況の抽象化／なぜ起きたか／今後の進め方・チェック観点。機密情報なし>"
```

`self-improvement` ラベルが無ければ作る:

```bash
gh label create self-improvement --description "セッション振り返りから抽出した自己改善" --color FBCA04 2>/dev/null || true
```

採用ゼロなら「改善点なし」で終了する（無理に起票しない）。

## 出力

起票した Issue 番号と要点のリスト、または「改善点なし」。

## 注意

- **この skill は起票まで**。コード修正はしない（`triage-improvements` の責務）。
- jsonl にはユーザーの生の発言・パス・場合によっては機密が含まれる。**手順 5 の publicity-review を必ず通す**。
- 起票は小さく具体的に。1 Issue = 1 学び。
