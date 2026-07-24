---
paths:
  - "**/*.test.ts"
  - "**/*.test.tsx"
  - src/test/**
---

# テスト規約

## ファイル配置

- テストは実装ファイルと同じディレクトリに colocate する（vitest.config.mts の include は `src/**` を対象とする）
- 命名: `{ファイル名}.test.ts` / `{ファイル名}.test.tsx`
- 共通セットアップ・ヘルパーは `src/test/` に置く

## 実行コマンド

```bash
pnpm test                                   # 全テスト
pnpm test src/server/usecases/foo.test.ts   # 単一ファイル
pnpm test:watch                             # watch モード
```

## IMPORTANT: t-wada 原則 — モックをテストしない

テストはプロダクションコードをテストする。テスト内で「模倣」を定義してそれをテストしてはいけない。

```typescript
// ❌ NG: テスト内で独自関数を定義してテスト
function splitIntoChunks<T>(items: T[], chunkSize: number): T[][] {
  /* ... */
}

// ✅ OK: プロダクションコードを import してテスト
import { splitIntoChunks } from "@/shared/utils/array";
```

### 外部依存のモックは許容

外部 API・DB クライアントの `vi.mock` は適切。ただしモック対象以外のロジックは実際のコードを使う。

### テストが意味を持つかの確認

新しいテストを書いたら自問すること:

1. このテストはプロダクションコードの `import` を含んでいるか？
2. プロダクションコードにバグを入れたら、このテストは失敗するか？
3. プロダクションコードをリファクタリングしても、テストは（振る舞いが同じなら）通るか？

すべて Yes でなければ、そのテストは見直しが必要。

## IMPORTANT: Testing Library クエリ優先順位 — getByRole を優先する

ユーザー操作に近い、壊れにくいクエリを優先する。

### 優先順位（高→低）

1. `getByRole` — アクセシビリティツリーに基づく。**最も推奨**
2. `getByLabelText` — フォームのラベル
3. `getByPlaceholderText` — placeholder
4. `getByText` — テキストコンテンツ
5. `getByDisplayValue` — フォームの現在値
6. `getByAltText` — alt 属性
7. `getByTitle` — title 属性（壊れやすい）
8. `getByTestId` — data-testid（最終手段）

```typescript
// ❌ NG: title 属性に依存（aria-label 等に変更されると壊れる）
screen.getByTitle("閉じる");

// ✅ OK: accessible name（role）で取得（実装変更に強い）
screen.getByRole("button", { name: "閉じる" });
```

### `getByTestId` の使用について

`data-testid` はテスト専用の属性であり、ユーザー体験とは無関係。以下の場合のみ使用する:

- `getByRole` 等で取得できない要素（インタラクティブでない要素等）
- 上記のどのクエリも使えない場合の最終手段
