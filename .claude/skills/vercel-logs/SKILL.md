---
name: vercel-logs
description: Vercel CLI を使用してランタイムログを調査する。本番/プレビュー環境のエラー調査、Serverless/Edge 関数内部の pino ログ確認に使う。
---

# Vercel ランタイムログ調査

`npx vercel@latest` を使って Vercel のランタイムログを CLI から調査する。

## 前提

- scope / project 名はハードコードしない。`vercel link` 済みなら `.vercel/project.json` から解決し、無ければユーザーに確認する
- 認証済みであること（`npx vercel@latest whoami` で確認）

## 重要: --json を必ず使う

テキスト出力（デフォルト）では Serverless / Edge 関数内部の pino ログ詳細が表示されない。
`--json` を使うことで `message` フィールドに関数内部のログ JSON が含まれる。

## 基本コマンド

### ログ検索（過去のログを取得）

```bash
npx vercel@latest --scope <scope> logs \
  --project <project> \
  --query "検索キーワード" \
  --since 7d \
  --no-branch \
  --no-follow \
  --json \
  --limit 50
```

### 必須オプション

| オプション            | 理由                                            |
| --------------------- | ----------------------------------------------- |
| `--scope <scope>`     | チームを指定                                    |
| `--project <project>` | プロジェクトを指定                              |
| `--no-follow`         | ストリーミングモードを無効化（過去ログ取得時）  |
| `--no-branch`         | ローカル git ブランチによる自動フィルタを無効化 |
| `--json`              | 関数内部のログ詳細を取得するために必須          |

### フィルタオプション

| オプション      | 用途            | 例                         |
| --------------- | --------------- | -------------------------- |
| `--query`       | 全文検索        | `--query "Report"`         |
| `--level`       | ログレベル      | `--level error`            |
| `--source`      | ソース種別      | `--source serverless`      |
| `--status-code` | HTTP ステータス | `--status-code 500`        |
| `--since`       | 開始時刻        | `--since 7d`, `--since 1h` |
| `--limit`       | 最大件数        | `--limit 100`              |
| `--environment` | 環境            | `--environment production` |

## JSON ログのパース

`--json` の出力は 1 行 1 JSON。`message` フィールド内にさらに pino の JSON が入れ子になっている。

```bash
npx vercel@latest --scope <scope> logs \
  --project <project> \
  --query "キーワード" \
  --since 7d \
  --no-branch --no-follow --json --limit 50 \
  2>&1 | grep -v "^npm warn" | grep -v "^Vercel CLI" | grep -v "^WARN" | grep -v "^Fetching" \
  | python3 -c "
import sys, json
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    try:
        obj = json.loads(line)
        msg = json.loads(obj.get('message', '{}'))
        ts = msg.get('timestamp', '')
        level = msg.get('level', '')
        log_msg = msg.get('msg', '')
        print(f'[{ts}] [{level}] {log_msg}')
        for k, v in msg.items():
            if k not in ('level', 'timestamp', 'pid', 'host', 'node_version', 'msg'):
                print(f'  {k}: {json.dumps(v, indent=2, ensure_ascii=False) if isinstance(v, (dict, list)) else v}')
    except:
        pass
"
```

## 調査の流れ

1. **認証確認**: `npx vercel@latest whoami` / `npx vercel@latest teams ls`。別アカウントの場合は `npx vercel@latest login` でログインし直す
2. **まず広めに検索**: エラーに関連するキーワードで `--since 7d` から始める
3. **絞り込み**: `--level error` / `--status-code 500` / logger の固定フィールド（`requestId` 等）で絞る
4. **エラー詳細**: JSON 出力の `message` フィールド内の `err` オブジェクトに詳細が含まれる

## テキスト出力（--json なし）で見えるもの・見えないもの

| 見える                           | 見えない                 |
| -------------------------------- | ------------------------ |
| リクエスト URL、ステータスコード | 関数内部の pino ログ詳細 |
| Node.js DeprecationWarning       | エラーオブジェクトの中身 |
| Prisma エラー（一部）            | ログの構造化フィールド   |

## 注意事項

- `vercel logs` をデプロイメント URL 付きで実行すると `--follow` が暗黙的に有効になりストリーミングモードになる。過去ログの取得には `--no-follow` が必要
- ログの保持期間は Vercel プランに依存する
- `npm warn` が大量に出るが無視してよい
