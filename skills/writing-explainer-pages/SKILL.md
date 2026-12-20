---
name: writing-explainer-pages
description: 仕組み・構成・比較・調べた結果を、人が読む説明の資料として、図を中心にした HTML のページ（Claude の artifact と Notion の HTML ブロックを含む）にする。図は references の図解の一覧から選んで写し、書いたあとは資料の直し方の一覧と見比べて直す。文は yomiyasu、見た目は unslop で整える。見出しを読み手の問いの形にし、文を減らして図に移す。「図解して」「説明資料を作って」「artifact にまとめて」「HTML のページにして」「この内容をページで説明して」「Notion に HTML ブロックで図を入れて」と言われた場合に使う。「図解」「資料」と言われなくても、調べた内容や設計を人に見せる形にまとめる流れになったら、この skill を使う。Notion の本文（文章・チェックリスト）を書くときは writing-notion-docs を使い、その中の HTML ブロックだけをこの skill で作る。アプリの画面やコンポーネントの UI を作るときは frontend-design と unslop を使い、この skill は使わない。
---

# writing-explainer-pages

説明の資料を、図を中心にした1枚の HTML のページにする。読み手は、この会話を持っていない人。会話では通じた前提も、ページの中で分かるように書く。

この skill は、何をどの順で使うかと、利用者が決めた見せ方の決まりを書く。

| 何を | 従うもの |
|---|---|
| 文（見出し・説明・表の中の文） | `yomiyasu` の SKILL.md |
| 資料の型・見出しの並び・色の役割・ページの土台 | `references/page-outlines.md` と `references/page-skeleton.html` |
| 図と表の選び方・描き方 | `references/diagram-index.md` と `references/diagram-templates.html` |
| 書いたあとの直し | `references/fix-index.md`（見本は `references/fix-catalog.html`） |
| 見た目（色・余白・文字・AI が作ったように見えるところ） | `unslop` の SKILL.md |
| render の確認 | `scripts/check-page.js` と playwright-cli |

## 1. 読む

作る前に、`yomiyasu` と `unslop` の SKILL.md、`references/page-outlines.md`、`references/diagram-index.md` を読む。artifact にするときは、Artifact のツールの説明に従い `artifact-design` も読む。書いたあとで合わせ直すと、ページ全体の書き直しになるため。

`diagram-templates.html` と `fix-catalog.html` は全体を読まない。どちらも大きく、索引から選んだ ID の範囲だけを抜き出せば足りる。

## 2. 見出しの構成を決めて見せる

- 頼んだ人が見出しを示したときは、その見出しで書く。示していないときは、`page-outlines.md` の3つの型（説明型・説得型・報告型）から1つ選び、その並びを基本の形にして、中身に合わせて変える。自分の理解用の解説と、他の人への説明（変更の説明）は、同じファイルの「よく使う形」の並びを使う。
- 見出しは、読み手が持つ問いの形にする（例: 「RTMP とは何か」「なぜライブ配信では RTMP を使うのか」）。問いの形だと、読み手は目次を見ただけで、自分の疑問の答えがどこにあるかを探せる。
- 見出しは、読み手が問いを持つ順に並べる。前の章の答えが、次の章の問いの前提になるようにする。順が逆だと、読み手は先の章を読まないと今の章が分からない。
- ページの題は、内容に合う2〜4語の名前にする。題はタブやギャラリーに出るので、長い説明文だと切れて読めない。
- 章ごとに、使う図を `diagram-index.md` から自分で選ぶ。利用者に図の種類を尋ねない。選び方は `diagram-index.md` の「図の選び方」の手順に従う。
- 見出しごとに、その問いへの答えを1文で決める。答えが1文で書けない見出しは、問いが大きすぎるので分ける。
- 構成（題、見出しと答えの1文の一覧、章ごとの図の ID）を利用者に見せ、OK が出てから書く。構成が違うと本文をすべて書き直すことになるので、いちばん安い段階で確かめる。利用者が構成を先に渡したときは、それに従う。

## 3. 書く

### 土台
- ページは `references/page-skeleton.html` を写して書く。題・結論・目次・章の枠と色のトークンが入っているので、余白・目次・色を毎回作らずに済む。

### 文と図の分け方
- 文を減らす。図や表に入れられる内容は、図や表に入れる。文は図の説明と、図にできない理由づけだけにする。読み手は文より先に図を見て、図で分からない所だけ文を読むため。
- 補足はトグル（`<details>` など）に隠さず、本文の流れの中に書く。トグルは開かれないことが多く、流し読みする読み手に届かない。補足が長すぎて本文に入らないなら、その補足は図にするか削る。
- 要らない補助のラベルを付けない（例: 見出しの上の小さな英字、「Step 1」の飾り、図の横の説明の札、「ポイント」の見出し）。図や表の形と並びに意味を語らせる。ラベルは情報を足さずに目を止める所を増やし、AI が作ったページに見える原因にもなる。

### 色
- 色は `diagram:css` の `:root` のトークンだけを使い、色の値を直に書かない。トークンはライトとダークの両方の値を持ち、OS の設定で切り替わるので、直に書いた色は片方のモードで読めなくなる。色の役割と強調のしかたは `references/page-outlines.md` の「色の役割」に従う。

### 図（SVG）
- 選んだ図は、`diagram-index.md` の「抜き出し方」のコマンドで、図の範囲と `diagram:css`・`diagram:defs` を抜き出してページに写す。文字と数字はページの中身に書き換え、形と色の使い方は変えない。
- 動くのは、続けて動く図（`move-`）と、資料の直し方の「動き」（`fix-motion-`）だけにする。スマホや PC の操作、データの流れ、状態の移り変わり、具体例の話は `move-` で見せる。写すもの（`motion:css`・`motion:js`・`diagram:js`）と動きの付け方は `diagram-index.md` に従う。
- ページの頭に、どういう事象かを先に見せる冒頭の概要（`move-06`）を置いてよい。置き方は `page-outlines.md` に従う。
- 文でも図でも、用語は言い換えず、その分野でふつうに使う言葉（Cookie・トークン・スクリプト・エスケープなど）をそのまま使う。「ログインの鍵」「仕込み」のように分かりやすくしようとした言い換えは、かえって何のことか分からなくなる。他の職種の読み手が止まりそうな用語は、初めて出る所で一言説明する（`fix-story-13`）。
- SVG は横にスクロールする枠に入れ、`min-width` を viewBox の幅にそろえる。幅に合わせて縮めると、スマートフォンで図の中の文字が読めない大きさになる。スクロールさせれば、文字の大きさを保てる。
- 図の中の文字は 12.5px 以上にする。4章の `check-page.js` がこれより小さい文字を見つける。
- 文字を線や枠と重ねず、文字と枠のあいだに余白をとる。重なると読めず、どの箱の文字かも分からなくなる。

## 4. 確かめる

1. 本文に `yomiyasu` の run と verify を通す。ページの本文を抜き出したファイルを渡す。HTML のタグのまま渡すと、検査がタグを文として読んでしまう。
2. playwright-cli でページを開き、幅 390 と 1280 のそれぞれで `<skill のディレクトリ>/scripts/check-page.js` を eval する。`ok` が false なら、出た所をすべて直す。`check-page.js` は、図の文字の大きさとはみ出しのほか、章が3〜6個か（`sections`）と、各章の見出しのすぐ下に答えの1文があるか（`noAnswer`）を見る。playwright-cli は `file://` を開けないので、ページのあるディレクトリを `python3 -m http.server` で配って開く（サーバーは終わったら止める）。
   ```bash
   python3 -m http.server 8790 --bind 127.0.0.1 --directory /path/to/dir   # 別のプロセスで動かしておく
   playwright-cli -s=check open http://127.0.0.1:8790/page.html
   playwright-cli -s=check resize 390 844
   playwright-cli -s=check eval "$(cat <skill のディレクトリ>/scripts/check-page.js)"
   playwright-cli -s=check resize 1280 900
   playwright-cli -s=check eval "$(cat <skill のディレクトリ>/scripts/check-page.js)"
   playwright-cli -s=check screenshot --full-page --filename=page-1280.png
   playwright-cli -s=check set-color-scheme dark
   playwright-cli -s=check screenshot --full-page --filename=page-1280-dark.png
   ```
3. 2のスクリーンショットをライトとダークの両方で見て、3章の決まり（ラベル・トグル・色・重なり）が守られているかを確かめる。check-page.js が見つけない決まりもあるため。
4. `fix-index.md` の「こう見えたら」の列とページを見比べ、当てはまる行の直し方を当てる。見本の形を見たいときは、`fix-catalog.html` から `<!-- f:ID -->` の範囲だけを抜き出す。

## 5. 公開する

- artifact は Artifact のツールで公開する。
- Notion の HTML ブロックにするときは、`page-skeleton.html` を使わず、図（`d:ID` の範囲と `diagram:css`・`diagram:defs`）だけを入れる。題・目次・見出しは Notion の本文に書く。固定の目次やスクリプトは、Notion の中では動かないことがあるため。書き込みは writing-notion-docs の手順で行い、書く場所と HTML を見せ、OK が出てから書き込む。
- 直すときは、ページ全体を書き直さず、直す所だけを小さく直す。全体を書き直すと、利用者が確かめ済みの所まで変わってしまう。
- 直す前の版を、別の名前のファイルに残す（例: `name.v5.html`）。直した結果が悪かったときに戻せるようにするため。
- 直したあとは4章をもう一度通し、同じ file_path で公開する。file_path を変えると URL が変わり、利用者が共有したリンクが古い版を指したままになる。

## 6. コメントに応える

- 利用者がページにコメントを付けたら、そのコメントの場所に説明を書き足す。コメントは、そこで読み手がつまずいたという印なので、別の場所や会話の中で答えても、次の読み手には届かない。トグルにせず本文に書く。
- 書き足したら、どこに何を書き足したかを報告する。利用者がページを開き直さなくても確かめられるようにするため。
- 説明を足すたびに、ほかに削れる文がないかを見る。足すだけだと、ページが文の多い状態に戻る。
