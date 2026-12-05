---
name: creating-pull-requests
description: GitHub PRをdraftで作成する。コミット内容からタイトル・descriptionを自動生成し、`gh pr create --draft`で作成する。ユーザーが「PR作りたい」「PRを出して」「プルリクエスト作成」「PRお願い」「レビュー出したい」「push してPR作って」と言った場合や、実装完了後にPR作成の流れになった場合に使う。running-dev-flow から draft PR を出すときにも呼ばれる。
---

# creating-pull-requests

## 手順

### ステップ1: ベースブランチを決める

PRのマージ先（ベースブランチ）を次の順で決める。以降の `<base>` はここで決めたブランチを指す:

1. 引数で指定されたブランチ
2. `git config branch.<現在のブランチ>.gh-merge-base` の値（`creating-git-branches` が作成元を記録している）
3. リポジトリのデフォルトブランチ

```bash
<skill のディレクトリ>/scripts/base-branch.sh [引数のブランチ]
```

決めたブランチを標準出力に、どの方法で決めたかを標準エラーに出す。

`gh pr create` も `--base` がなければ同じ順で決めるが、確認と rebase に使うため、ここで明示的に決めておく。

### ステップ2: 現状を把握する

以下を**並列**で実行し、PRに含まれるコミットと変更内容を把握する:

```bash
git branch --show-current
git log --oneline <base>..HEAD
git log <base>..HEAD --reverse --format='%B---COMMIT_SEPARATOR---'
git diff <base>..HEAD --name-only
```

**中断条件** — 以下のいずれかに該当する場合は処理を止め、理由を伝える:

- 現ブランチがベースブランチまたはデフォルトブランチである — 保護ブランチへの直接pushが発生するため。
- ベースブランチからのコミットがない — PRに含める変更がないため。

### ステップ3: PRタイトルを組み立てる

PRタイトルは、コミットメッセージの1行目と同じ形（Conventional Commits の prefix 付き）にする。squash でマージしたときに、そのままコミットの1行目になるため。

- コミットが1つなら、その1行目をそのまま使う。
- コミットが複数あるなら、PR 全体の変更を表す1行を、コミットメッセージの1行目の規則（prefix、体言止め、50文字以内）で書く。prefix は変更の主な目的に合うものを選ぶ。

```text
feat: 記事の一覧と詳細を返す API を追加
fix: ログイン時のエラーハンドリングを修正
```

### ステップ4: PR descriptionを作成する

プロジェクトに `.github/PULL_REQUEST_TEMPLATE.md` がある場合はそれを読み込み、ベースにする。

コミットメッセージの本文（3行目以降）を、テンプレートの冒頭コメント・ヘッダ行の直後・最初の `##` 見出しの手前に挿入する。`## 動作確認` は後述の手順に従って埋め、それ以外のセクション（`## チェックリスト` 等）はそのまま残す。

**挿入イメージ（テンプレートがある場合）:**

```markdown
※リリースフローについては [deploy.md](...) を確認してください。

[コミットメッセージの3行目以降をここに挿入]

## 動作確認

...
```

テンプレートがない場合は、コミットメッセージの本文（3行目以降）をそのまま description とする。

**複数コミットがある場合:**

- 「なぜ必要なのか？」に相当する背景・課題の記述は、各コミットの内容が自然につながるよう文章としてまとめ直す。
- 「変更内容」に相当する箇条書きも、コミット単位ではなく変更の意味単位でまとめる。

#### テーブルを足したとき

migration でテーブルを足したり、テーブル同士の関係を変えたりした場合は、mermaid の ER 図を入れる。GitHub が図として描くので、コミットメッセージの ASCII アートの図より読みやすい。足したテーブルと、それにつながる既存のテーブルだけを描く。

コミットメッセージから写した本文にテーブルの ASCII アートの図があれば、その図を ER 図に置き換える。図を残したまま足すと、同じ図が2つ並ぶため。ASCII の図がなければ、変更内容の後に入れる。

````markdown
```mermaid
erDiagram
  posts ||--o{ post_taggings : "付けたタグ"
  tags ||--o{ post_taggings : "付けた記事"
  posts {
    boolean featured "おすすめに出すか（追加）"
  }
```
````

#### 画面を変えたとき

撮った変更前後の画像や動画は、PR を出したあとに `uploading-pr-media` が本文に追記する。どちらを撮るかは、dev-flow.md の「撮るもの」で決まっている。画像と動画は PR に添付して上げるので、PR がまだないここでは書かない。

#### 動作確認の記載

`## 動作確認` には、レビュアーが手動で画面上から確かめるべき項目をチェックリスト形式で記載する。

dev-flow.md（`"$(git rev-parse --absolute-git-dir)/dev-flow.md"`）に「動作確認」の節があれば、その項目をそのまま写す（先頭の「撮るもの」の行と、その下の「テストを足すもの」は写さない）。動画はその項目に沿って撮ってあり、変えると合わなくなるため。なければ `planning-manual-checks` で項目を決める。

テンプレートに `## 動作確認` がある場合はその配下に挿入し、ない場合は変更内容の後にセクションごと追加する。

#### 設計書があるとき

dev-flow.md の「設計書:」の行にパスがあれば、変更内容の後（ER 図を入れたならその後）、`## 動作確認` の前に、設計書の全文を折りたたんで入れる。設計書はコミットしないので、レビュアーが設計を読めるのは PR の本文だけになる。変更内容の下に置くのは、変更内容を読んで詳しく知りたくなったときに、すぐ開けるようにするため。折りたたむので、動作確認までの距離は変わらない。

設計書は、実装中に直したものも含めて、今のファイルの中身をそのまま写す。要約や書き換えはしない。人が承認したものだから。`<summary>` の後と `</details>` の前に空行を入れる。空行がないと、中の Markdown が描かれない。

```markdown
<details>
<summary>設計書</summary>

[設計書の全文をここに写す]

</details>
```

本文が GitHub の上限（65,536 文字）を超えるなら、設計書は入れず、入れなかったことをステップ5で伝える。

#### 文章の見直し

複数コミットをまとめ直した文章は、`yomiyasu`（英語なら `humanizer`）で推敲してから提示する。動作確認の項目は `planning-manual-checks` で、コミットメッセージをそのまま使った部分は `committing-git-changes` で見直し済み、設計書は人が承認済みなので、手を入れない。

### ステップ5: ユーザーに確認する

以下を提示して承認を得る:

- **PRタイトル**
- **PR description**（全文）
- **ベースブランチ**: `<base>`（ステップ1でどの方法で決めたかを添える）
- **コミットメッセージ**: `git log <base>..HEAD --reverse --format='%H%n%B'` の各コミットの全文。running-dev-flow はコミットのときに確認を取らないので、ここで見てもらう。committing-git-changes から整理したコメントを受け取っていれば、それも添える
- **開発環境**: dev-flow.md の「開発環境:」に URL があれば出し、PR を出す前に触って確かめてもらう

確認を出す前に、Herdr の中で動いていれば（`$HC_TERMINAL_ID` がある）、git graph のパネルを開く。コミットの並びを目で見て確かめてもらうため。graph はフォーカスしたペインのリポジトリを描くので、先に自分のペインにフォーカスする。失敗したら（レイアウトに `panel` がないなど）、開かずに続ける。

```bash
herdr-app do agent.focus --terminal "$HC_TERMINAL_ID"
herdr-app do layout.show --id panel
```

dev-flow.md があれば、確認を出す前に状態を `ユーザー待ち` にする。

ユーザーがタイトルやdescriptionの修正を求めた場合は反映してから進む。

コミットメッセージの修正を求められたら、push の前なので、そのコミットを止めてメッセージを差し替える。直したものをもう一度見せる。

```bash
GIT_SEQUENCE_EDITOR="sed -i '' 's/^pick <短いハッシュ>/edit <短いハッシュ>/'" git rebase -i <base>
git commit --amend -F <直したメッセージのファイル>
git rebase --continue
```

開発環境で問題が見つかったと言われたら、PR を出さずに止まる。running-dev-flow から呼ばれていれば、その「不具合を見つけたとき」に従って直してから、もう一度ここに来る。

### ステップ6: rebase & push & PR作成

承認後、以下を順に実行する:

1. ベースブランチの最新をrebase:

   ```bash
   git pull --rebase origin <base>
   ```

   コンフリクトが発生した場合はユーザーに伝えて処理を中断する。自動でコンフリクト解消は行わない。

2. リモートにpush（未pushの場合）:

   ```bash
   git push -u origin HEAD
   ```

3. draft PRを作成:

   ```bash
   gh pr create --draft --base <base> --title "タイトル" --body "$(cat <<'EOF'
   description全文
   EOF
   )"
   ```

4. Copilot にレビューを依頼する:

   ```bash
   gh pr edit <PRのURL> --add-reviewer @copilot
   ```

   コマンドが成功しても、Copilot のコードレビューを使えないアカウント（Copilot Free など）では、依頼が付かない。直後に `gh pr view <PRのURL> --json reviewRequests --jq '[.reviewRequests[].login]'` を見て、Copilot がいなければ依頼できなかったとする。失敗したときも同じ。PR の作成は済んでいるので止めず、依頼できなかったことを伝える。dev-flow.md があれば「決めたこと」に `Copilot: 依頼できない` と書く。

5. ベースブランチがリポジトリのベースでなく、まだマージされていない作業ブランチなら、`stacking-pull-requests` の 2 で GitHub のスタックにつなぐ。

6. 作成されたPRのURLと、Copilot に依頼できたか、スタックにつないだかをユーザーに表示する。

## 禁止事項

- コミットの作成はしない。`committing-git-changes` の役割のため。変更は、ステップ5でコミットメッセージの修正を頼まれたときだけ、push の前に行う。
