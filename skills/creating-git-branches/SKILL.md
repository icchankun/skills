---
name: creating-git-branches
description: gitブランチ名をConventional Branch規則に従って決め、worktreeとして作成する。会話の文脈・チケット・差分からブランチ名を自分で決め、最新のdevelop（なければデフォルトブランチ）から切る。作成元のブランチを指定されたときだけ、その上に積み（stacked PR）、stacking-pull-requests を呼ぶ。「ブランチを切りたい」「新しいブランチ」「worktreeを作りたい」「この作業用のブランチ」と、ブランチや worktree の作成を直接頼まれた場合と、dispatching-tasks から呼ばれた場合に使う。チケットや実装方針を渡されて作業を始めるときは dispatching-tasks を使い、このスキルから始めない。
---

# creating-git-branches

gitの差分や会話の文脈をもとに、[Conventional Branch](https://conventional-branch.github.io) 命名規則に従ったブランチ名を決め、worktreeとして作成する。

ブランチ名は自分で決め、候補を並べてユーザーに選ばせない。名前は後から変えられるので、選択肢を読ませる手間の方が高くつく。

作成元は聞かない。指定がなければ、今どのブランチにいても最新のベースから切る。積むのは、作成元のブランチを指定されたときだけにする。積むと PR の出し方そのものが変わり、どの変更に依存するかは頼む側が知っているため。

## 手順

### ステップ1: 作業内容の把握

以下のコマンドを**並列**で実行:

- `git diff`
- `git diff --cached`
- `git status`（`-uall` は使わない）
- `git branch --show-current`
- `git fetch origin`
- `git branch -a --list 'develop' 'origin/develop'`
- `gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name'`

何をする作業かを、次の順で読み取る:

1. 引数・会話の文脈（Issue や Notion チケットの内容を含む）
2. 差分

どちらからも読み取れないときだけ、ユーザーに作業内容を1回質問する。

### ステップ2: チケット番号の特定

引数・会話・リンクからチケット番号を拾う。

- GitHub Issue: `https://github.com/<owner>/<repo>/issues/42` → `42`
- Notion などで `PROJ-123` 形式のIDがある: `PROJ-123`

見つからなければチケット番号なしで命名する。番号の有無をユーザーに尋ねない。

### ステップ3: ブランチ名を決める

後述の「Conventional Branch 命名規則」に従って1つに決める。

同名のブランチが既にある場合は、説明部分を変えて別の名前にする。

### ステップ4: 作成元を決める

以降、`develop` があれば `develop`、なければリポジトリのデフォルトブランチを「ベース」と呼ぶ。

作成元は次のとおりに決める:

1. 引数や会話で作成元のブランチを指定されたら、そのブランチ。ベース以外のブランチなら、その上に積む（stacked PR）
2. 指定がなければ、今どのブランチにいても、リモートの最新のベース（`origin/<ベース>`）

ローカルのベースは古いことがあるので、ベースから切るときは必ず `origin/<ベース>` を使う。

### ステップ5: worktreeの作成

`git wt`（`git worktree` のラッパー）でworktreeを作成する:

```bash
<skill のディレクトリ>/scripts/create-worktree.sh <ブランチ名> <作成元> <PRのマージ先>
```

スクリプトは、worktree を作り、追跡先を外し、PR のマージ先を `branch.<ブランチ名>.gh-merge-base` に記録する。

- `origin/<ベース>` から切ると、追跡先が `origin/<ベース>` になる。そのままだと `git pull` でベースを取り込み、状態表示もベースとの比較になるので、スクリプトが外す。指定されたブランチの上に積んだときは追跡先が付かないので、何もしない。
- `<PRのマージ先>` は、ベースから切ったときはベースの名前（`origin/` を付けない）、指定されたブランチの上に積んだときはそのブランチの名前。`creating-pull-requests` と `gh pr create` はこれを PR のマージ先に使う。
- 指定されたブランチの上に積んだときは、続けて `stacking-pull-requests` の 1 で手元のスタックに足す。

### ステップ6: 報告

作成したブランチ名・作成元・worktreeのパスを1行ずつ伝える。名前を変えたいと返された場合は、`git wt -m <旧名> <新名>` でブランチと worktree のディレクトリをまとめて改名する。

## Conventional Branch 命名規則

参考: [Conventional Branch](https://conventional-branch.github.io)

### フォーマット

```text
<type>/<description>
<type>/<ticket-id>-<description>  （チケット番号がある場合）
```

### タイプ一覧

変更の主目的に最も合うタイプを選ぶ:

| type | 用途 | 例 |
|------|------|------|
| `feat` | 新機能の追加 | `feat/add-login-page` |
| `fix` | バグ修正 | `fix/header-alignment-bug` |
| `chore` | コード以外のタスク | `chore/update-dependencies` |
| `refactor` | リファクタリング | `refactor/extract-auth-service` |
| `docs` | ドキュメント | `docs/update-readme` |
| `test` | テスト | `test/add-user-model-specs` |
| `ci` | CI設定 | `ci/add-lint-workflow` |
| `perf` | パフォーマンス改善 | `perf/optimize-query` |

### 命名ルール

- 小文字（`a-z`）、数字（`0-9`）、ハイフン（`-`）だけを使う。
- 単語はハイフンで区切る。
- ハイフンやドットを連続・先頭・末尾に置かない。
- 簡潔かつ目的が明確に伝わる英語の名前にする。

良い例:

- `feat/add-user-profile` — 目的が明確で簡潔。
- `fix/PROJ-42-null-author-name` — チケット番号と問題の内容がわかる。
- `refactor/extract-auth-middleware` — 何をリファクタするかが具体的。

悪い例:

- `feat/update` — 何を追加するのか分からない。
- `fix/bug` — どのバグかわからない。
- `feat/Add-User-Profile-Page` — 大文字が混ざっている。
- `feat/add_user_profile` — アンダースコアではなくハイフンを使う。

## 禁止事項

- `git commit` はこのスキル内では実行しない。
