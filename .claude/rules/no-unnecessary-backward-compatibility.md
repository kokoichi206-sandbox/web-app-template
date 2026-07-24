---
paths:
  - src/**
  - prisma/**
---

# 後方互換性の過剰対応を防ぐ

## IMPORTANT: 大原則

このテンプレートから作るアプリはモノリス（全コードが同時にデプロイされる）を前提とするため、**後方互換性は原則不要**。変更は同じ PR で全参照箇所に反映する。外部公開 API を持つようになった場合はこの原則を見直すこと。

| 判定             | 条件                                                                           |
| ---------------- | ------------------------------------------------------------------------------ |
| **不要（原則）** | 内部の型・関数・コンポーネント・DB スキーマ・URL の変更                        |
| **唯一の例外**   | 外部起点の非同期入力で、到着タイミングを制御できない場合のみ（Webhook 再送等） |

迷ったら「このコードの利用者は全員このリポジトリ内にいるか？」→ Yes なら後方互換性は不要。

## NG パターン

### NG1: 未使用・重複フィールドの残存

```typescript
// ❌ NG: 旧フィールドを残す / 新旧二重フィールド
type ApiResponse = {
  taxType: string; // 後方互換性のため残す
  entries?: Entry[];
};

// ✅ OK: 未使用フィールドを削除し、全参照箇所を一括更新
type ApiResponse = {
  entries?: Entry[];
};
```

### NG2: `@deprecated` 放置・互換ラッパー

```typescript
// ❌ NG: deprecated を宣言して移行しない / 旧関数をラッパーとして残す
/** @deprecated findMatchingRules を使用 */
function findRules(userId: string) {
  return findMatchingRules(userId);
}

// ✅ OK: 同じ PR で全参照を移行し、旧コードを削除
```

`@deprecated` を付けたら同じ PR で全参照の移行と旧コードの削除まで完了する。

### NG3: re-export による互換性維持

```typescript
// ❌ NG: 移動後に旧パスから re-export
// src/client/features/items/constants.ts
export { STATUS_OPTIONS } from "@/shared/constants/status";

// ✅ OK: 移動先パスで直接 import するよう全参照箇所を更新
import { STATUS_OPTIONS } from "@/shared/constants/status";
```

## 唯一の例外: 外部起点の非同期入力

| カテゴリ                     | 具体例                    | 理由                             |
| ---------------------------- | ------------------------- | -------------------------------- |
| 外部サービスの API 仕様変更  | 決済 API のバージョン移行 | 新旧フォーマットの混在期間が発生 |
| Webhook の再送・遅延イベント | 決済 Webhook のリトライ   | 旧フォーマットイベントが遅延到着 |
| OAuth callback の非同期到着  | 外部サービスの認可フロー  | 認可フロー中のデプロイで不整合   |
