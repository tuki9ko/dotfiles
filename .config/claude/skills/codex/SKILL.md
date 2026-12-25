---
name: codex
description: |
  Codex CLI (OpenAI) に実装・リファクタリング・調査タスクを委譲するスキル。
  トリガー: "codex", "codexに任せて", "codexで実装", "codexに調査させて",
  実装タスク・大量の機械的変更・長時間かかる処理を依頼されたとき。
user_invocable: true
---

# Codex 委譲スキル

Codex CLI を Bash 経由で実行し、タスクを委譲する。

## 実行コマンド

### 調査・レビュー・分析（書き込み不要）
codex exec --sandbox read-only --cd <プロジェクトルート> "<依頼内容>" < /dev/null

### 実装・リファクタリング（書き込みあり）
codex exec --sandbox workspace-write --cd <プロジェクトルート> "<依頼内容>" < /dev/null

## プロンプトのルール

Codex に渡す依頼文には必ず以下を含めること：
- 「確認や質問は不要です。具体的な提案・修正案・コード例まで自主的に出力してください。」
- 対象ファイルのパス、期待する完了条件（テストが通る等）
- 変更してはいけないファイル・範囲があれば明記

## 完了後の処理

1. Codex の変更差分を `git diff` で確認する
2. 自分（Claude）がレビューし、問題点があれば指摘・修正する
3. テストを実行して結果を報告する