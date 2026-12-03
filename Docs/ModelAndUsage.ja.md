# モデルと利用制限

[English](ModelAndUsage.md)

このテンプレートが Claude Code をプランの利用制限内に収めるための仕組みと、その調整方法です。内容は 2026 年 12 月時点の Anthropic 公式ドキュメントに基づきます（末尾にリンク）。

## 制限の仕組み

- サブスクリプションの使用量は、全モデル・全 Claude Code セッション・claude.ai のチャットで合算されます。「session limit」「weekly limit」は共通なので `/model` を切り替えても解消しません。モデル別の「Opus limit」の場合は別モデルに切り替えれば続けられます。
- Opus は Sonnet よりかなり多く枠を消費し、Haiku は少なく済みます。
- 毎ターン、コンテキストの中身がすべて再送されます。長いセッションほど 1 メッセージあたりのコストが上がるため、モデル選びと同じくらいコンテキストの大きさが効きます。

## 用途別のモデル

| モデル（エイリアス） | 用途 |
| --- | --- |
| `haiku` | 検索・読み取り・機械的な編集・ログの要約 |
| `sonnet` | 日常の実装・テスト・レビュー（基本はこれ） |
| `opus` | 設計・難しいデバッグ・広範囲のリファクタリング |
| `opusplan` | プランモードでは Opus で計画し、実行は Sonnet |
| `sonnet[1m]` / `opus[1m]` | より大きなコンテキストが必要な長いセッション |

`/model <エイリアス>` で切り替えます（Enter でデフォルトとして保存、`s` でこのセッションのみ）。起動時に `claude --model sonnet` とすることもできます。同じモデルのまま深さと使用量を調整するには `/effort low|medium|high|xhigh|max` を使います。

## テンプレートが設定するもの

```mermaid
flowchart LR
  Main["メインセッション<br/>（あなたの /model）"] -->|広い検索| Explore["Explore<br/>haiku"]
  Main -->|差分のレビュー| Reviewer["code-reviewer<br/>sonnet"]
  Main -->|ドキュメント更新| Docs["docs-syncer<br/>sonnet"]
  Main -->|その他のサブエージェント| GP["general-purpose など<br/>env により sonnet"]
```

| 場所 | 設定 | 効果 |
| --- | --- | --- |
| `.claude/agents/Explore.md` | `model: haiku` | 組み込みの Explore を上書き（サブスクリプションでは本来 Opus で動く） |
| `.claude/agents/CodeReviewer.md`、`DocsSyncer.md` | `model: sonnet` | レビューとドキュメント更新を、新しく安いコンテキストで行う |
| `.claude/settings.json` | `env.CLAUDE_CODE_SUBAGENT_MODEL: "sonnet"` | `model` 指定のないサブエージェントがメインのモデルではなく Sonnet で動く |
| `.claude/skills/Handoff/` | `/handoff` | 作業状態を保存し、`/clear` 後に小さいコンテキストで再開できる |
| `UserRequests.md` 11 章 | ルール | Claude が必要な範囲だけ読み、検索を委譲し、出力を絞り、`/clear`・`/compact`・モデル切替を提案する |
| `UserRequests.md`「Compact instructions」 | ルール | `/compact` や自動圧縮で何を残すか |
| `CLAUDE.md` | HTML コメント | コメントは Claude が読む前に除去されるので、人間向けの説明はトークンを消費しない |

2 つのスキルは `disable-model-invocation: true` なので、コマンドを打つまで説明文もコンテキストに入りません。

## 効果の大きい習慣

1. 無関係なタスクの間では `/clear`。後で戻るなら先に `/handoff`。
2. 長いタスクを同じセッションで続けるときは `/compact <残したいこと>`。
3. ファイルは貼り付けず `@path/to/File.ts` で指す。
4. 大きな変更はプランモード（Shift+Tab）か `opusplan` で、高いモデルには計画だけさせる。
5. `/usage` と `/context` で何が枠を使っているか確認し、使わない MCP サーバーは `/mcp` で無効化する。
6. `CLAUDE.md` と import 先の合計は 200 行程度まで。長い手順はスキルへ、ファイル種別ごとのルールは `paths:` 付きで `.claude/rules/` へ。

## カスタマイズ

- 探索を強くしたい: `.claude/agents/Explore.md` の `model: haiku` を `sonnet` にするか、ファイルを消して組み込みの Explore に戻す。
- サブエージェントもメインと同じモデルにしたい: `.claude/settings.json` の `env` ブロックを削除する。
- 全サブエージェントを 1 つのモデルに固定したい: `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` も `"1"` にする（各エージェントの `model` は無視される）。
- 自分のデフォルトモデルは共有設定ではなく `.claude/settings.local.json`（git 管理外）で指定する。例: `{ "model": "opusplan" }`

## 出典

- [Manage costs effectively](https://code.claude.com/docs/en/costs)
- [Model configuration](https://code.claude.com/docs/en/model-config)
- [Create custom subagents](https://code.claude.com/docs/en/sub-agents)
- [How Claude remembers your project](https://code.claude.com/docs/en/memory)
- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Models, usage, and limits in Claude Code](https://support.claude.com/en/articles/14552983-models-usage-and-limits-in-claude-code)
