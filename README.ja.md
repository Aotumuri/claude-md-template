# Claude MD Template

[English](README.md)

全プロジェクトに同じ Claude Code ルール（`CLAUDE.md`）と、Anthropic 公式のガイドに沿った使用量節約用のサブエージェント・スキルを配るテンプレートリポジトリです。SessionStart フックがこのテンプレートリポジトリを週 1 回程度チェックし、新しいルールがあれば派生プロジェクトに自動で適用してコミットします。また、Claude のコミットに必ずあなたが co-author として入るようにするフックも含みます。

## クイックスタート: Claude Code に貼るだけ

プロジェクト（新規・既存どちらでも）で `claude` を起動し、次を貼り付けます:

```text
Claude Code テンプレート https://github.com/Aotumuri/claude-md-template をこのリポジトリに導入してください。

1. 最初に私に確認する: あなたが行うすべてのコミットに co-author を入れるか、入れるなら誰か（"名前 <メール>"）。
2. リポジトリ外の一時ディレクトリにテンプレートを shallow clone する（git clone --depth 1）。
3. その Scripts/Install.sh を、このリポジトリのルートを第 1 引数にし、--coauthor "<私の回答>" か --no-coauthor を付けて実行し、出力を見せる。
4. CLAUDE.md が元からあった場合は、import される .claude/Instructions/UserRequests.md と突き合わせる。プロジェクト固有の内容は「## Claude Notes」の下へ移し、ルールの衝突は私が判断できるよう一覧にする。私の内容は削除しない。
5. .claude/skills/FillClaudeNotes/SKILL.md の手順に従って「## Claude Notes」を埋める（新しいスキルはこのセッションでは未読み込みの場合があるので、ファイルを直接読む）。
6. Conventional Commits で小さく分けてコミットする:「chore: install claude-md-template」→「docs: fill Claude Notes」。
7. 一時 clone を削除し、何が変わったかと、新しいフック・サブエージェント・スキルを読み込むために claude を再起動すべきことを日本語で教える。
```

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

- [Docs/ModelAndUsage.ja.md](Docs/ModelAndUsage.ja.md): モデルの選び方とテンプレートの使用量節約策
- [Docs/UpdateFlow.ja.md](Docs/UpdateFlow.ja.md): ルール更新が派生プロジェクトに届く仕組み

## 手動セットアップ

新規プロジェクト — GitHub で **Use this template** を押すか:

```bash
gh repo create MyProject --template <owner>/claude-md-template --private --clone
```

既存プロジェクト:

```bash
git clone https://github.com/<owner>/claude-md-template.git
```

```bash
claude-md-template/Scripts/Install.sh path/to/MyProject --coauthor "Your Name <you@example.com>"   # または --no-coauthor
```

その後、この README はプロジェクト自身の README に置き換え、Claude Code で `/fill-claude-notes` を実行してください。

## 2 回目以降の実行

プロジェクトで `claude` を起動するだけです。新規セッション開始時にフックが自動で走り、取得は最大 7 日に 1 回、テンプレートに新バージョンがあれば自動で適用・コミットし、なければ何も表示しません。

フック・settings・サブエージェント・スキルの変更も取り込むには（フックが同期するのはルールのみ）、次を貼り付けます:

```text
このプロジェクトの claude-md-template 設定を https://github.com/Aotumuri/claude-md-template の最新版に更新してください。

1. リポジトリ外の一時ディレクトリに shallow clone する。
2. その .claude/Instructions/UserRequests.md と、こちらのものの差分を取り、ルールの変更点を要約して見せる。
3. その Scripts/Install.sh をこのリポジトリのルートを引数にして実行する（冪等で、私の設定・co-author の選択・追加のエージェントやスキルは残る）。
4. git diff --stat を見せ、「chore: update claude-md-template」でコミットし、一時 clone を削除して、claude の再起動を促す。
```

全プロジェクトのルールを変えるには、このリポジトリの `.claude/Instructions/UserRequests.md` を編集し、1 行目のバージョンを上げて push します。

## 主な CLI

| コマンド | 用途 |
| --- | --- |
| `Scripts/Install.sh <dir> [--coauthor "名前 <メール>" \| --no-coauthor]` | 別プロジェクトへのインストール／再インストール（冪等。既存の設定・エージェント・スキルは残る）。フラグで co-author チェックを有効／無効にする |
| `/handoff`、`/fill-claude-notes` | スキル: `/clear` 前の状態保存、プロジェクトノートの下書き |
| `/model sonnet`、`/model opusplan` | タスクに応じたモデル選択（[ModelAndUsage](Docs/ModelAndUsage.ja.md) 参照） |
| `/usage`、`/context` | 使用量とコンテキストの内訳を確認 |
| `rm -rf .claude/State && .claude/Hooks/CheckUpstreamUpdate.sh` | 今すぐ更新チェック |
| `CLAUDE_UPSTREAM_CHECK_DAYS=1` | 環境変数: チェック間隔（日）を変更 |
| `CLAUDE_COAUTHOR` | 環境変数（`.claude/settings.json` 内、インストール時のフラグで設定）: co-author として記載する人。`""` でチェック無効 |
| `CLAUDE_UPSTREAM_REPO=<owner/name>` | 環境変数: 別のテンプレートリポジトリ（fork など）を参照。ブランチは `CLAUDE_UPSTREAM_BRANCH` |

## クレジット

ルールは [konbraphat51 さんの CLAUDE.md Gist](https://gist.github.com/konbraphat51/af909a374c59d306c2d2b3fd7788507e) を参考に制作しました。
