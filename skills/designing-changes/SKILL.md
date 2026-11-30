---
name: designing-changes
description: 実装の前に、Elephant-Goldfish Model（EGM）で設計書を作る。grilling で「なぜ」を詰め、egm-draft で設計書を書き、egm-review で文脈を持たないサブエージェント（金魚）にレビューさせ、人の承認をもらって設計書のパスを返す。「設計して」「設計書を書いて」と言われた場合と、ほかの skill から呼ばれた場合に使う。考えを詰めるだけなら grilling、既にある設計書のレビューだけなら人が egm-review を直接呼ぶので、このスキルは使わない。実装とコミットはしない。
---

# designing-changes

象（この会話）が設計書を書き、金魚（文脈を持たないサブエージェント）が設計書だけを読んでレビューし、人が承認する。ここで決めるのは、どの skill をどの順で使うかだけ。各段のやり方は EGM の SKILL.md に従う。

## 誰が何を聞くか

| 聞くこと | 聞く skill |
|---|---|
| なぜ（背景・課題・対応方針） | grilling |
| どう作るか（構成・データ・境界） | egm-draft |

grilling では実装の判断を聞かない。egm-draft は設計の判断に推す案を付けない決まりなので、そのまま従う。同じ問いを2回聞かないため。

## EGM の SKILL.md の読み方

EGM の skill はモデルから呼べない（`disable-model-invocation: true`）。SKILL.md をファイルとして読み、この会話のまま従う。

- Claude Code なら、`~/.claude/plugins/installed_plugins.json` の `egm@egm` の `installPath` が plugin の root。`<root>/skills/<skill>/SKILL.md` を読む。SKILL.md の中の `${CLAUDE_PLUGIN_ROOT}` は、この root に読み替える。
- Codex なら、使える skill の一覧に出る egm の SKILL.md のパスを使う。plugin の root は、その SKILL.md の3つ上のディレクトリ。
- plugin が見つからなければ止まり、入れ方を伝える。Claude Code は `/plugin marketplace add google/elephant-goldfish-model` と `/plugin install egm@egm`、Codex は `codex plugin marketplace add google/elephant-goldfish-model` と `codex plugin add egm@egm`。入れたら新しいセッションを開く。

金魚のレビューには新しいサブエージェントが要る。使えなければ、egm-review の決まりどおり止まり、同じ会話でのレビューは金魚のレビューではないと伝える。

## 書く場所

- 設計書: 置き場所を渡されたらそこに書く。egm-draft が保存先を聞いたら、そのパスで答える。渡されていなければ egm-draft が聞くのに任せる。
- 下書きと報告（`discussion_summary.md`、`design_draft.md`、review の報告）: 設計書が git リポジトリの中なら、その git dir の下に置く。commit されず、作業ツリーにも散らからない。外なら作業ディレクトリに置く。

  ```bash
  echo "$(git -C <設計書のディレクトリ> rev-parse --absolute-git-dir)/egm"
  ```

  EGM の SKILL.md を読む前に、`EGM artifact directory: <上の絶対パス>` の1行を会話に書き出す。EGM はこの行を見て、下書きと報告を書く場所を決める。
- 設計書が作業ディレクトリの外にあり、egm-review が作業ディレクトリの外のリンクを含めるか聞いてきたら、設計書と同じリポジトリのファイルは含める。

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
3. **金魚にレビューさせる。** egm-review を読んで従う。TargetFile は2の設計書。モードは egm-review がユーザーに聞く。Interactive のモードなら、指摘は egm-review の中で egm-resolve に進む。Consolidated のモードは `consolidated_review_report.md` を書いて終わるので、続けて egm-resolve を読んで従い、その報告の指摘を仕分ける。
4. **承認をもらう。** `goldfish_review_report.md` が `Status: resolved` になり、ユーザーが設計書を承認したら終える。報告のファイルがあるだけでは承認にならない。
5. **返す。** 設計書の絶対パスと、なぜの要約を返して終える。

## 規律

- 実装しない。設計書もコミットしない。コミットは呼び出し元かユーザーがする。
- EGM の手順の中では、EGM の SKILL.md の決まりに従う（1回に1問、案に順位を付けない、下書きを会話に貼らない）。
