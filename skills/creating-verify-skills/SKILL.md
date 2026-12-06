---
name: creating-verify-skills
description: 対象のリポジトリの README・bin/dev・Procfile・docker-compose.yml・seed を読み、そのリポジトリでアプリを起動して画面を触るための手順を、リポジトリの .claude/skills/verify/SKILL.md に書く。下書きのとおりに実際に起動し、変更した画面を開けるまで直してから、人に読んでもらう。verify はコミットせず、.git/info/exclude で手元だけに置く。「verify を作って」「起動の手順を skill にして」「このリポジトリの verify skill を書いて」と言われた場合に使う。テスト・lint・レビューの手順は書かない（テストと lint は CI や pre-commit、レビューは reviewing-git-diffs の役割）。書いた verify は running-dev-flow・capturing-screens・recording-manual-checks がアプリを起動するときに使う。
---

# creating-verify-skills

リポジトリごとに、アプリの起動と触り方だけを書いた verify skill を作る。起動のしかたはリポジトリごとに違い、毎回 README から調べ直すと時間がかかり、同じ所ではまるため。

verify に書くのは、アプリを動かして触るまでにする。テスト・lint・レビューは別の仕組み（CI・pre-commit・reviewing-git-diffs）が受け持つので、入れない。

verify はコミットしない。共有のリポジトリに、自分用に置くため。

## 1. 今あるものを見る

verify は、メインの worktree（`.git` ディレクトリを持つ checkout）に置く。worktree の中で頼まれても、メインの worktree で作業する。worktree へは `git wt` が作るときにメインから写すため（`wt.copy`）。すでにある worktree には写らないので、要るなら手で写す。

```bash
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
test -f "$main/.claude/skills/verify/SKILL.md"
```

コミットに入らないよう、まだなければ exclude に足す。`info/exclude` は手元だけで効き、どの worktree でも共通。

```bash
ex="$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
grep -qx '/.claude/skills/verify' "$ex" || echo '/.claude/skills/verify' >> "$ex"
```

あれば、それを下書きとして 4 から始める。起動して確かめ、ずれていた所だけを直す。合っている所は書き直さない。

## 2. 読む

次のうち、あるものを読む。

- `README.md` と、そこから辿れるセットアップの文書
- `bin/dev`・`bin/setup` などの起動のスクリプト
- `Procfile`・`Procfile.dev`
- `docker-compose.yml`・`compose.yaml`
- seed（`db/seeds.rb`・`db/seeds/`・`prisma/seed.ts` など）
- `.env.example` など、要る環境変数の見本

## 3. 下書きする

`$main/.claude/skills/verify/SKILL.md` に、次の形で書く。どの節も、そのまま打てるコマンドと、開く URL で書く。

```markdown
---
name: verify
description: このリポジトリのアプリを手元で起動し、ログインして、変えた画面を開いて触るときに使う。テスト・lint・レビューには使わない。
---

# verify

## 起動
<依存のサービス（DB など）を立てるコマンド、アプリを立てるコマンド、ポート>
起動した印: <ログの1行。例 `Listening on http://127.0.0.1:3000`>

## ログイン
<seed にある開発用のユーザーと、ログインの画面の URL・手順>

## データ
<画面を開くのに要るデータの入れ方（seed・fixture など）と、入るデータの中身>

## 触って確かめる
<主な画面の URL と、そこへの辿り方>

## 片付け
<止めるコマンド、残るプロセスやポート、消してよいファイル>

## はまりどころ
<起動やログインで失敗しやすい所と、その直し方>
```

- 起動した印は、ログに必ず1回出る行にする。印が出るまで待ってから画面を開けば、起動の途中で開いて失敗するのを避けられるため。
- パスワードは seed やリポジトリの文書にある開発用のものだけを書く。本物の利用者や共有の環境の秘密の値は書かない。verify は共有のリポジトリの中に置くので、誤って add されても漏れないようにするため。
- DB の migration や seed は、ほかの worktree と DB を共有しているかを書き添える。共有していると、ほかの worktree のデータを壊すため。

## 4. 起動して確かめる

下書きのとおりに、上から順に動かす。書いていない手を足して動かしたら、それも下書きに足す。

- 起動のコマンドは `hc run --bg --name app env PATH="$PATH" …` で動かし、ログに起動した印が出るのを待つ。
- 画面は `playwright-cli` で開く。ブラウザの扱いは `<skill のディレクトリ>/../recording-browser-videos/references/browser.md` に従う。
- 変更した画面（なければ、ログインのあとに最初に出る画面）を開き、スクショで中身が出ていることを見る。
- 失敗したら、原因と直し方を「はまりどころ」に書き、下書きを直してやり直す。
- 同じ所で2回続けて失敗したら止まり、どこで何が足りないかをユーザーに伝える。

開けたら、片付けの節のとおりに止め、プロセスやポートが残っていないかを見る。

## 5. 人に読んでもらう

見せる前に、書いた verify に秘密らしい値（トークン・本物のパスワード・鍵）が入っていないかを見る。入っていたら消す。

書いた verify のパスと、4 で確かめたこと（開いた URL・起動した印）をユーザーに伝え、読んでもらう。直す所を言われたら、直して 4 からやり直す。

OK が出たら終える。`git status` に verify が出ていないことを見る。出ていたら、1 の exclude が抜けている。

## 規律

- テスト・lint・レビューの手順を書かない。
- 本番や共有の環境に向けて起動しない。手元で起動するアプリだけを書く。
- verify をコミットしない。
