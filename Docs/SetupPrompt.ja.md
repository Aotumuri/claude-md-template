# セットアッププロンプト

[English](SetupPrompt.md)

対象プロジェクトで起動した Claude Code に、下のブロックを 1 つコピーして貼り付けるだけで導入が完了します。書き換えは不要です。

## このプロジェクトに導入する（新規・既存どちらでも）

```text
Claude Code テンプレート https://github.com/Aotumuri/claude-md-template をこのリポジトリに導入してください。

1. リポジトリ外の一時ディレクトリに shallow clone する（git clone --depth 1）。
2. その Scripts/Install.sh をこのリポジトリのルートを引数にして実行し、出力を見せる。
3. CLAUDE.md が元からあった場合は、import される .claude/Instructions/UserRequests.md と突き合わせる。プロジェクト固有の内容は「## Claude Notes」の下へ移し、ルールの衝突は私が判断できるよう一覧にする。私の内容は削除しない。
4. .claude/skills/FillClaudeNotes/SKILL.md の手順に従って「## Claude Notes」を埋める（新しいスキルはこのセッションでは未読み込みの場合があるので、ファイルを直接読む）。
5. Conventional Commits で小さく分けてコミットする:「chore: install claude-md-template」→「docs: fill Claude Notes」。
6. 一時 clone を削除し、何が変わったかと、新しいフック・サブエージェント・スキルを読み込むために claude を再起動すべきことを日本語で教える。
```

## 導入済みプロジェクトを最新テンプレートに更新する

```text
このプロジェクトの claude-md-template 設定を https://github.com/Aotumuri/claude-md-template の最新版に更新してください。

1. リポジトリ外の一時ディレクトリに shallow clone する。
2. その .claude/Instructions/UserRequests.md と、こちらのものの差分を取り、ルールの変更点を要約して見せる。
3. その Scripts/Install.sh をこのリポジトリのルートを引数にして実行する（冪等で、私の設定や追加のエージェント・スキルは残る）。
4. git diff --stat を見せ、「chore: update claude-md-template」でコミットし、一時 clone を削除して、claude の再起動を促す。
```

## 利用制限対策だけ入れる

コーディングルールは要らず、使用量の節約策だけ欲しいプロジェクト向け:

```text
https://github.com/Aotumuri/claude-md-template から、次のものだけをこのリポジトリにコピーしてください: .claude/agents/（haiku の Explore、sonnet の code-reviewer と docs-syncer）、.claude/skills/Handoff/、.claude/settings.json の "env" ブロック、.claude/Instructions/UserRequests.md の 11 章「Usage limits and context economy」と「Compact instructions」（こちらの CLAUDE.md の末尾に追記）。既存のファイルと設定は残してください。コミットは「chore: add usage-saving Claude setup」。
```

各設定の意味は [ModelAndUsage.ja.md](ModelAndUsage.ja.md) を参照。
