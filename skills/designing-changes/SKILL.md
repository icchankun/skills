---
name: designing-changes
description: 実装の前に、Elephant-Goldfish Model（EGM）で設計書を作る。grilling で「なぜ」を詰め、egm-draft で設計書を書き、egm-review で文脈を持たないサブエージェント（金魚）にレビューさせ、指摘を直したら設計を図にした HTML を開いて人の承認をもらい、設計書のパスを返す。人に聞くのは、なぜ・設計の判断・最後の承認だけで、ほかの確認は飛ばして最後まで進める。「設計して」「設計書を書いて」と言われた場合と、ほかの skill から呼ばれた場合に使う。考えを詰めるだけなら grilling、既にある設計書のレビューだけなら人が egm-review を直接呼ぶので、このスキルは使わない。実装とコミットはしない。
---

# designing-changes

象（この会話）が設計書を書き、金魚（文脈を持たないサブエージェント）が設計書だけを読んでレビューし、人が承認する。ここで決めるのは、どの skill をどの順で使うかと、EGM の確認のどれを人に聞き、どれを飛ばすかだけ。各段のやり方は EGM の SKILL.md に従う。

## 人に聞くこと

人に聞くのは次の3つだけ。人は途中の承認をせず、最後に HTML でまとめて確かめる。

| 聞くこと | 聞く skill |
|---|---|
| なぜ（背景・課題・対応方針） | grilling |
| 設計の判断（構成・データ・境界など、決め方が複数あるもの） | egm-draft の決まりどおり、案と trade-off を並べて選ばせる。推す案は付けない |
| 最後の承認 | この skill の手順4 |

grilling では実装の判断を聞かない。同じ問いを2回聞かないため。

設計の判断には、次のものも入る。どれも人の知識か判断が要るため。

- egm-draft の Step 4 で、`Alternatives Weighed` がないときに捨てた案を聞くこと
- egm-draft の Step 6.1 で、なぜと設計書が食い違ったときに、どちらにするかを聞くこと
- egm-resolve で `ESCALATE` になった指摘

## 飛ばす確認

EGM の SKILL.md は、ほかにも人に確認を求める。次の確認は人に出さず、決まった答えで進める。確認の名前は EGM の SKILL.md の見出しに合わせてあるので、EGM が更新されたら同じ名前で探す。

| skill | 確認 | 答え |
|---|---|---|
| egm-draft | Step 1.3 Verify State・Step 1.4 Consensus | `discussion_summary.md` を読めたら確認せずに書き始める |
| egm-draft | Step 1.5 Resolve Author | `git config user.name`。なければ `GIT_AUTHOR_NAME` |
| egm-draft | Section Approval Gate（Step 2〜5） | 承認したものとして次の節へ進む。チャットには書いた節の名前だけを出す |
| egm-draft | Step 6.2 Target Directory | 置き場所を渡されたらそのパス。渡されていなければ Option 0（egm-draft が見つけたディレクトリ。既定は `docs/designs/`） |
| egm-review | Step 1.2 `GoldfishContext` | 足すものはない |
| egm-review | Step 1.3 作業ディレクトリの外のリンク | 設計書と同じリポジトリのファイルは含め、URL とほかのリポジトリのものは含めない |
| egm-review | Step 2 Curated Pipeline Preset Selection | `Step` に `uninterrupted` を渡すので、選択は出ない |
| egm-review | Step 3 Ambiguous / Multiple Candidate Headers | Option 0（いちばん当たりそうな行）で分ける |
| egm-review | Step 3 No Implementation Plan Found | 実装の節を足してから review をやり直す。egm-draft の Step 5 が飛ばされているため |
| egm-review | Interactive Checkpoint Gates | `uninterrupted` なので出ない |
| egm-resolve | Step 1.1 Standalone Human Mode | `TargetFile`・`LineRange`・`FindingsList` をすべて渡して Automated Mode で呼ぶ |
| egm-resolve | Step 4 Interactive Resolution Gate | `PROPOSE FIX` はすべて受け入れて設計書に反映する。`CONTEST` と `DECLINE` はそのまま閉じる。`ESCALATE` だけを1問ずつ人に聞き、答えを設計書に書き足すか、変えずに閉じる |

ここにない確認が EGM の SKILL.md に出てきたら、飛ばさずに人に聞く。答えを決めずに飛ばすと、人の知らないうちに設計が決まるため。

## EGM の SKILL.md の読み方

EGM の skill はモデルから呼べない（`disable-model-invocation: true`）。SKILL.md をファイルとして読み、この会話のまま従う。

- Claude Code なら、`~/.claude/plugins/installed_plugins.json` の `egm@egm` の `installPath` が plugin の root。`<root>/skills/<skill>/SKILL.md` を読む。SKILL.md の中の `${CLAUDE_PLUGIN_ROOT}` は、この root に読み替える。
- Codex なら、使える skill の一覧に出る egm の SKILL.md のパスを使う。plugin の root は、その SKILL.md の3つ上のディレクトリ。
- plugin が見つからなければ止まり、入れ方を伝える。Claude Code は `/plugin marketplace add google/elephant-goldfish-model` と `/plugin install egm@egm`、Codex は `codex plugin marketplace add google/elephant-goldfish-model` と `codex plugin add egm@egm`。入れたら新しいセッションを開く。

金魚のレビューには新しいサブエージェントが要る。使えなければ、egm-review の決まりどおり止まり、同じ会話でのレビューは金魚のレビューではないと伝える。

## 書く場所

- 設計書: 置き場所を渡されたらそこに書く。渡されていなければ、egm-draft が見つけたディレクトリ（既定は `docs/designs/`）に書く。
- 下書きと報告（`discussion_summary.md`、`design_draft.md`、review の報告、`design.html`）: 設計書が git リポジトリの中なら、その git dir の下に置く。commit されず、作業ツリーにも散らからない。外なら作業ディレクトリに置く。

  ```bash
  echo "$(git -C <設計書のディレクトリ> rev-parse --absolute-git-dir)/egm"
  ```

  EGM の SKILL.md を読む前に、`EGM artifact directory: <上の絶対パス>` の1行を会話に書き出す。EGM はこの行を見て、下書きと報告を書く場所を決める。

## 手順

1. **なぜを詰める。**
   - この会話でなぜが決まっていれば、聞き直さない。例: 先に grilling を終えた、チケットの背景・課題・対応方針をユーザーが確かめた。
   - 決まっていなければ、grilling で詰める。
   - アイデア自体が固まっていない（チケットがなく、背景か課題が言えない）なら、grilling の代わりに egm-brainstorm を読んで従う。`concepts_brief.md` ができたら2へ進む。

   決まったなぜを、artifact directory の `discussion_summary.md` に次の形で書く。egm-draft はこのファイルを読み、なぜを聞き直さない。

   ```markdown
   # <機能名>
   ## 背景
   ## 課題
   ## 対応方針
   ## 決めたこと
   ## やらないこと
   ## Alternatives Weighed
   ```

   `Alternatives Weighed` には、なぜを詰める中で捨てた案と、捨てた理由を書く。egm-draft はこの見出しの名前で探し、なければ却下した案をユーザーに聞き直す。捨てた案がなければ「なし」と書く。
2. **設計書を書く。** egm-draft を読んで従う。Context File には、1で書いたファイルを渡す。
3. **金魚にレビューさせ、指摘を直す。** egm-review を読み、`TargetFile` に2の設計書、`Step` に `uninterrupted` を渡して従う。`consolidated_review_report.md` ができたら、egm-resolve を読み、その報告の指摘を「飛ばす確認」の表どおりに仕分けて直す。`goldfish_review_report.md` が `Status: resolved` になったら4へ進む。
4. **HTML で見せて承認をもらう。**
   - artifact directory に `design.html` を作る。`writing-explainer-pages` に従い、図を中心にした1枚のページにする。その skill の「構成を見せて OK をもらう」手順は飛ばし、次の構成を使う。artifact や外部には公開しない。
     1. なぜ作るか（背景・課題・対応方針）
     2. 何を作るか（構成とデータの流れを図にする）
     3. 何を決めたか（判断ごとに、選んだ案・捨てた案・理由を表にする）
     4. 金魚は何を指摘し、どう直したか（指摘ごとに、受け入れた・閉じた・人に聞いたのどれかを付ける）
     5. 何をやらないか、何が残るか
   - 承認を聞く前に、必ず `design.html` をブラウザで開く（macOS は `open <絶対パス>`、Linux は `xdg-open <絶対パス>`）。人は HTML を見て承認するので、開かずに承認を聞かない。開けなかったときだけ、`design.html` の絶対パスを会話に書き、開いてもらってから聞く。
   - 直す所を言われたら、設計書を直し、`design.html` を作り直して開き、もう一度聞く。
   - ユーザーが承認したら5へ進む。報告のファイルや HTML があるだけでは承認にならない。
5. **返す。** 設計書の絶対パスと、なぜの要約を返して終える。

## 規律

- 実装しない。設計書もコミットしない。コミットは呼び出し元かユーザーがする。
- EGM の手順の中では、「飛ばす確認」の表で決めた所のほかは、EGM の SKILL.md の決まりに従う（1回に1問、案に順位を付けない、下書きを会話に貼らない）。
