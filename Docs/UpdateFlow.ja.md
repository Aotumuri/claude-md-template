# テンプレート更新フロー

[English](UpdateFlow.md)

ルールは `CLAUDE.md` が import する `.claude/Instructions/UserRequests.md` にあり、1 行目にバージョン（`# User Requests v1.1.0`）を持ちます。このテンプレートから作ったプロジェクトはテンプレートリポジトリにより高いバージョンがないかを確認し、見つかればルールファイルを置き換えて自動でコミットします。例外はルールファイルに未コミットのローカル変更がある場合だけで、そのときは上書きせず、Claude がマージ方法をあなたに確認します。

```mermaid
sequenceDiagram
  participant U as User
  participant CC as Claude Code
  participant H as CheckUpstreamUpdate.sh
  participant R as claude-md-template repo
  participant G as git
  U->>CC: claude 起動（新規セッション）
  CC->>H: SessionStart (matcher: startup)
  alt .claude/State/UserRequests.latest.md が存在
    H-->>CC: リマインド（ローカル変更のため保留中の更新）
  else 7 日以内にチェック済み
    H-->>CC: （何もしない）
  else
    H->>R: gh api（または raw.githubusercontent.com）
    R-->>H: UserRequests.md vX.Y.Z
    H->>H: .claude/State/LastUpstreamCheck を記録
    alt リモート <= ローカル
      H-->>CC: （何もしない）
    else ルールファイルに未コミットの変更あり
      H->>H: .claude/State/UserRequests.latest.md を保存
      H-->>CC: 通知 + マージ手順
      CC->>U: 双方の変更を要約し、マージ方法を確認
    else
      H->>H: Instructions/UserRequests.md を上書き
      H->>G: そのファイルだけを commit（docs:、Co-Authored-By 付き）
      H-->>CC: 「自動更新済み」通知
      CC->>CC: 新しいルールを読み直す
      CC->>U: 1 行で通知
    end
  end
```

## 詳細

- テンプレートの更新方法: ルールを編集し、1 行目のバージョンを上げて `main` に push。
- 取得は `gh api` を優先（ログイン済みなら private リポジトリでも可）、失敗時は公開 raw URL。
- バージョンは `sort -V` で比較し、リモートが厳密に高いときだけ適用します。
- コミットメッセージは `docs: update UserRequests to vX.Y.Z from claude-md-template` で、ルールファイルだけを含むため、ステージ済みの作業には触れません。`CLAUDE_COAUTHOR` が自分自身でなければ co-author として記載します。
- コミットに失敗した場合（git リポジトリでない、マージ中、git フックの失敗など）もファイルは置き換えられ、Claude にコミットするよう伝えます。
- 更新を取り消すには `git revert <commit>`。テンプレートがさらに新しいバージョンを出すまで再適用されません。
- ネットワーク／認証エラー時は何も出さず、タイムスタンプも更新しないため次のセッションで再試行します。
- `.claude/State/` は git 管理外で、マシン／clone ごとにチェック時刻と保留ファイルを持ちます。
- matcher が `startup` なので、resume / clear / compact では実行されません。
- 同期されるのはルールファイルのみです。フック・settings・サブエージェント・スキルの変更は、`Scripts/Install.sh` を再実行する（または [README](../README.ja.md) の更新プロンプトを貼る）と反映されます。

## Co-author フック

`.claude/Hooks/RequireCoAuthor.sh`（PreToolUse、`Bash`）は、`Co-Authored-By: $CLAUDE_COAUTHOR` を含まない `git commit` コマンドをブロックし、追加すべき行を Claude に伝えます。Claude はその行を付けてやり直します。セッション開始時にも同じ行を表示するので、最初のコミットから正しく入ります。`CLAUDE_COAUTHOR` は `.claude/settings.json` の `env` にあり、インストール時に `--coauthor "名前 <メール>"` か `--no-coauthor` で選びます。`.claude/settings.local.json` で上書きでき、`""` にするとチェックを無効にできます。対象は Claude が行うコミットだけで、あなたがターミナルで行うコミットには影響しません。
