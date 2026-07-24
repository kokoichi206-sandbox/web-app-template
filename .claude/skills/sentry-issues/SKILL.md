---
name: sentry-issues
description: Sentry MCP を使用してプロジェクトの未解決エラーを収集し一覧表示する (project)
---

# Sentry Issues Collector

Sentry MCP を使用してプロジェクトの未解決エラーを収集し、一覧表示する。

## 手順

1. まず Sentry MCP の `find_organizations` ツールを使用して利用可能な組織を取得する
2. 次に `find_projects` ツールを使用してプロジェクト一覧を取得する
3. `search_issues` または `list_project_issues` ツールを使用して未解決の issue を取得する
4. 取得した issue を以下の形式で番号付きリストとして表示する

## 出力形式

```
## Sentry Issues 一覧

| # | Issue ID | タイトル | 発生回数 | 影響ユーザー数 | 最終発生日時 |
|---|----------|----------|----------|----------------|--------------|
| 1 | XXXXX    | Error... | 123      | 45             | 2025-01-07   |
| 2 | YYYYY    | ...      | ...      | ...            | ...          |

### 詳細

#### #1: [Issue タイトル]
- **Issue ID**: XXXXX
- **Culprit**: ファイルパス:行番号
- **最初の発生**: YYYY-MM-DD HH:MM
- **最後の発生**: YYYY-MM-DD HH:MM
- **発生回数**: N 回
- **影響ユーザー**: N 人
- **ステータス**: unresolved
- **Sentry URL**: https://sentry.io/...

(以降、各 issue について同様に詳細を記載)
```

## 注意事項

- issue の番号は後続の `/fix-sentry-issue` コマンドで解決対象を指定するために使用する
- 優先度が高い順（影響ユーザー数 × 発生回数）でソートして表示する
- 各 issue には Sentry 上の URL も含める
