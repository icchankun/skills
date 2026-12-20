# Rails で見ること

Ruby・Rails のコード（`*.rb`、`Gemfile`、`db/migrate`、`config/` など）を変えた PR で読む。[common.md](common.md) と同じく、括弧の中は、ふつうの重さ。

## DB とクエリ

- N+1 のクエリになっていないか。関連を読むなら `includes`・`preload`・`eager_load` で先に読んでいるか（件数が増えると遅くなるなら should）
- 件数の多いテーブルを、一度に全部メモリに読んでいないか。`find_each`・`find_in_batches` で分けているか（should）
- `update_all`・`delete_all` などが、一度に何件を処理するか。件数が多いとタイムアウトやロックにならないか（should）
- 検索や並べ替えに使うカラムに、インデックスがあるか。新しく足す検索条件なら、マイグレーションでインデックスも足しているか（should）
- `joins` で、思ったより多くの行にならないか（nit）
- あるかどうかだけを知りたいときに、`count` ではなく `exists?` を使っているか（nit）
- `where` に配列を渡すとき、空の配列が来たら何が起きるか（should）
- 一覧を返すときに、`order` で順番を決めているか。決めないと、DB によって順番が変わる（should）

## 層の分け方

- Controller に、業務のロジック（状態の判定・計算・複数のモデルの更新）が書かれていないか（nit。同じロジックが別の Controller にもあるなら should）
- 画面や API の都合のロジックと、業務のロジックが混ざっていないか（nit）
- ロジックが大きくなったときの置き場所（Service Object・Form Object など）が、リポジトリの採っている形と揃っているか（nit）
- ルーティングと Controller のアクションが、REST の形になっているか（nit）

置き場所の決まりはリポジトリによって違う。CLAUDE.md・AGENTS.md と近くの既存のコードを基準にし、採っていない形を持ち込む指摘はしない。

## セキュリティ

- SQL を文字列の連結や式展開で組み立てていないか（must）
- Strong Parameters で、受け取ってよい項目だけを許しているか（must）
- 他の人のリソースを読んだり変えたりできないか。`current_user` などで絞ってから探しているか（must）
- `html_safe`・`raw` などで、エスケープを外していないか（must）

## データの整合

- 足したカラムに入ってはいけない値を、validation で止めているか（should）
- モデルの validation だけでなく、DB の制約（NOT NULL・一意・外部キー）もあるか（should）
- 関連する行を消したとき、残った行がどうなるか（`dependent` など）（should）
- enum の値を変えたり並べ替えたりして、既にある行の意味が変わらないか（must）
- `save`・`update` の戻り値（false）を見ずに進んでいないか。`save!` を使うか、戻り値で分けているか（should）
- `update_columns`・`update_all`・`insert_all` などで、validation とコールバックを意図せず飛ばしていないか（should）

## トランザクションと例外

- まとめて成功するか失敗するかにしたい複数の更新が、1つのトランザクションに入っているか（must）
- 途中で失敗したとき、どこまで戻るか。rollback させたい例外が、中で握りつぶされていないか（must）
- トランザクションの中で、メールの送信や外部の API の呼び出しをしていないか。rollback しても取り消せない（should）
- トランザクションの中で `perform_later` していないか。commit の前にジョブが動き、まだない行を読むことがある（should）

## 同時に動いたとき

- 同じ行を2つのリクエストやジョブが同時に更新したとき、後から書いたほうが先の更新を消さないか。ロック（`with_lock`・`lock!`）か、条件つきの更新になっているか（should）
- 「なければ作る」（`find_or_create_by`、存在を確かめたあとの `create`）が、同時に2回走っても重複しないか。一意制約で止まるか（should）
- ジョブが再試行や二重の投入で2回動いても、結果が変わらないか（should）

## マイグレーション

- 戻せるか（`change` で戻せる書き方か、`down` があるか）（should）
- 本番の大きなテーブルで、長いロックや時間のかかる処理にならないか（インデックスの作成、カラムの追加・型の変更、既にある行の書き換え）（should）
- カラムを消すときに、先に `ignored_columns` を入れているか。ないと、デプロイ中に古いコードが消えたカラムを読んで落ちる（should）
- マイグレーションの中で、アプリのモデルクラスを使っていないか。後でモデルが変わると、古いマイグレーションが動かなくなる（nit）

## コールバック

- 新しく足すコールバックが、明示的な呼び出しで済まないか（nit）
- メールの送信・外部の API・ほかのモデルの更新のような、保存のほかに影響が出る処理をコールバックに入れていないか（should）

## Concern

Concern を足すか変えた差分で当てる。Concern を使っていないリポジトリで、Concern に切り出す指摘はしない。

- 1つのモデルでしか使わない処理を、Concern にしていないか。モデルの private メソッドで済まないか（nit）
- 新しく足す Concern が、Service Object・PORO・委譲で済まないか（nit）
- Concern に、保存の前後で値を変えるようなコールバックを入れていないか。入れるなら、副作用が名前かコメントで分かるか（should）
- include 先のメソッドや属性を、黙って前提にしていないか。要る値は引数で受け取るか、前提をコードで示しているか（例: `raise NotImplementedError`）（nit）
- Concern で `initialize` を定義していないか（should）
- Concern の中で、別の Concern を include していないか（nit）
- 名前が `Common`・`SharedUtils` のような曖昧なものでなく、機能を表しているか（例: `CsvExportable`）（nit）

## テスト

重さは [SKILL.md](../../SKILL.md) の決まりに従う。

- 変えた振る舞いに RSpec があるか

## ビュー

- ビューに、ヘルパーや Decorator に出せる複雑なロジックがないか（nit）
