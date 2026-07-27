# AGENTS.md

このリポジトリで動かすエージェント（Claude / Codex など）の共通ガイド。CLAUDE.md はこのファイルへの symlink。

## このリポジトリの位置づけ

Next.js プロジェクトの雛形。レイヤードアーキテクチャと ESLint カスタムルール、CI/CD の構成を提供し、新規プロジェクトはこれを複製して始める。
`src/` 配下は .gitkeep だけのディレクトリが大半で、真似できる実装例はほとんど無い。既存コードを探す代わりに `.claude/rules/` のパターンに従って書く。

## 設計方針

- 依存方向は `app → handlers → usecases → repositories → db`。外部 API は usecases から `server/lib/adapters/` を経由して呼ぶ。この向きを逆流させない。
- `src/server/` の外から import してよいのは `@/server/handlers/*` だけ。usecases 以下を直接呼ばせないための境界。
- Server Actions を既定にする。API Route は OAuth コールバック・Webhook・ファイルダウンロードのように、HTTP の形式そのものが必要な場合に限る。
- サーバーコードは throw せず Result 型で返す。環境変数は `process.env` を直接読まず `@/shared/env/` のスキーマ経由で参照する。
- DB のテーブル名・カラム名は snake_case。Prisma のモデルとフィールドは camelCase のまま `@map` / `@@map` で対応づける。
- スキーマを変えたら `npx prisma migrate dev` でマイグレーションを生成し、PR に同梱する。`pnpm db:generate` は Prisma Client の生成だけで、マイグレーションは作らない。

## 機械的に強制されているもの

上のレイヤー境界・Result 型・環境変数の制約は `eslint-rules/` のカスタムルールと `no-process-env` が error で落とす。落ちたら回避策を足さず設計側を直す。
`.claude/hooks/guard-prisma-migrations.sh` は適用済みマイグレーションの編集を拒否する。書き換えると checksum 検証が壊れるため、修正は新しいマイグレーションとして追加する。

## 実装ルール

作業対象に応じて `.claude/rules/` を読む。

- [server-side-boundaries.md](.claude/rules/server-side-boundaries.md) - レイヤー境界、withAuth、Server Actions と API Route の使い分け
- [error-handling.md](.claude/rules/error-handling.md) - Result 型と AppError
- [repository-patterns.md](.claude/rules/repository-patterns.md) / [usecase-patterns.md](.claude/rules/usecase-patterns.md) - 各層の実装パターン
- [external-api-adapters.md](.claude/rules/external-api-adapters.md) - 外部 API のラッパー
- [database-migrations.md](.claude/rules/database-migrations.md) - スキーマ変更の手順と DB 命名規則
- [coding-best-practices.md](.claude/rules/coding-best-practices.md) - 定数化・命名
