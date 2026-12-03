# Claude MD Template

[English](README.md)

全プロジェクトに同じ Claude Code ルール（`CLAUDE.md`）と、Anthropic 公式のガイドに沿った使用量節約用のサブエージェント・スキルを配るテンプレートリポジトリです。SessionStart フックがこのテンプレートリポジトリを週 1 回程度チェックし、新しいルールがあれば派生プロジェクトに自動で適用してコミットします。また、Claude のコミットに必ずあなたが co-author として入るようにするフックも含みます。

## ファイル構成

| パス | 役割 |
| --- | --- |
| `CLAUDE.md` | 入口。ルールを import し、プロジェクト固有の `## Claude Notes` を持つ |
| `.claude/Instructions/UserRequests.md` | ルール本体。1 行目にバージョン（`v1.1.0`） |
| `.claude/Hooks/CheckUpstreamUpdate.sh` | このテンプレートリポジトリとの週次チェック。新しいルールを適用してコミット（SessionStart フック） |
| `.claude/Hooks/RequireCoAuthor.sh` | `Co-Authored-By: $CLAUDE_COAUTHOR` のない Claude の `git commit` をブロック（PreToolUse フック） |
| `.claude/settings.json` | フックの登録、`CLAUDE_COAUTHOR` の設定、秘密の `.env` の読み取り禁止、モデル未指定のサブエージェントを Sonnet で実行 |
| `.claude/agents/Explore.md` | 組み込みの `Explore` サブエージェントを Opus ではなく Haiku で動かす |
| `.claude/skills/` | `/handoff`（`/clear` 前に状態を保存）と `/fill-claude-notes` |
| `Scripts/Install.sh` | 既存プロジェクトへのインストール |

- [Docs/SetupPrompt.ja.md](Docs/SetupPrompt.ja.md): Claude Code に貼るだけで導入・更新できるプロンプト
- [Docs/ModelAndUsage.ja.md](Docs/ModelAndUsage.ja.md): モデルの選び方とテンプレートの使用量節約策
- [Docs/UpdateFlow.ja.md](Docs/UpdateFlow.ja.md): ルール更新が派生プロジェクトに届く仕組み

## セットアップ

最短: プロジェクトで `claude` を起動し、[Docs/SetupPrompt.ja.md](Docs/SetupPrompt.ja.md) の導入プロンプトを貼り付けます。Claude がこのリポジトリを clone し、インストーラーを実行し、`## Claude Notes` を埋めてコミットまで行います。

手動の場合 — 新規プロジェクト — GitHub で **Use this template** を押すか:

```bash
gh repo create MyProject --template <owner>/claude-md-template --private --clone
```

既存プロジェクト:

```bash
git clone https://github.com/<owner>/claude-md-template.git
```

```bash
claude-md-template/Scripts/Install.sh path/to/MyProject
```

その後、この README はプロジェクト自身の README に置き換え、Claude Code で `/fill-claude-notes` を実行してください。

## 2 回目以降の実行

プロジェクトで `claude` を起動するだけです。新規セッション開始時にフックが自動で走り、取得は最大 7 日に 1 回、テンプレートに新バージョンがあれば自動で適用・コミットし、なければ何も表示しません。

全プロジェクトのルールを変えるには、このリポジトリの `.claude/Instructions/UserRequests.md` を編集し、1 行目のバージョンを上げて push します。

## 主な CLI

| コマンド | 用途 |
| --- | --- |
| `Scripts/Install.sh <dir>` | 別プロジェクトへのインストール／再インストール（冪等。既存の設定・エージェント・スキルは残る） |
| `/handoff`、`/fill-claude-notes` | スキル: `/clear` 前の状態保存、プロジェクトノートの下書き |
| `/model sonnet`、`/model opusplan` | タスクに応じたモデル選択（[ModelAndUsage](Docs/ModelAndUsage.ja.md) 参照） |
| `/usage`、`/context` | 使用量とコンテキストの内訳を確認 |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | 今すぐ更新チェック |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | 環境変数: チェック間隔（日）を変更 |
| `CLAUDE_COAUTHOR` | 環境変数（`.claude/settings.json` 内）: co-author として記載する人。自分に書き換えるか、`""` で無効化 |
| `CLAUDE_UPSTREAM_REPO=<owner/name>` | 環境変数: 別のテンプレートリポジトリ（fork など）を参照。ブランチは `CLAUDE_UPSTREAM_BRANCH` |

## クレジット

ルールは [konbraphat51 さんの CLAUDE.md Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e) を参考に制作しました。
