# Claude MD Template

[English](README.md)

全プロジェクトに同じ Claude Code ルール（`CLAUDE.md`）を配るテンプレートリポジトリです。SessionStart フックが[上流の Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e) を週 1 回程度チェックし、新しいルールがあれば適用前にあなたに確認します。

## ファイル構成

| パス | 役割 |
| --- | --- |
| `CLAUDE.md` | 入口。ルールを import し、プロジェクト固有の `## Claude Notes` を持つ |
| `.claude/Instructions/UserRequests.md` | Claude 向けに再構成したルール本体 |
| `.claude/Upstream/UserRequests.md` | 上流の生スナップショット（差分の基準） |
| `.claude/Hooks/CheckUpstreamUpdate.sh` | 週次の上流チェック（SessionStart フック） |
| `.claude/settings.json` | フックの登録 |
| `Scripts/Install.sh` | 既存プロジェクトへのインストール |

更新の仕組みは [Docs/UpdateFlow.ja.md](Docs/UpdateFlow.ja.md) を参照。

## セットアップ

新規プロジェクト — GitHub で **Use this template** を押すか:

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

その後、この README はプロジェクト自身の README に置き換えてください。

## 2 回目以降の実行

プロジェクトで `claude` を起動するだけです。新規セッション開始時にフックが自動で走り、取得は最大 7 日に 1 回、上流に新バージョンがない限り何も表示しません。

## 主な CLI

| コマンド | 用途 |
| --- | --- |
| `Scripts/Install.sh <dir>` | 別プロジェクトへのインストール／再インストール（冪等） |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | 今すぐ更新チェック |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | 環境変数: チェック間隔（日）を変更 |
| `CLAUDE_UPSTREAM_URL=<raw-url>` | 環境変数: 別の上流（自分の Gist fork など）を使う |
