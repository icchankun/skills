# Terraform で見ること

Terraform のコード（`*.tf`、`*.tfvars`、`.terraform.lock.hcl`）を変えた PR で読む。[common.md](common.md) と同じく、括弧の中は、ふつうの重さ。

## 作り直しとデータの消失

- 属性の変更で replace になり、DB やストレージのデータが消えないか（must）
- resource の名前や module の場所を変えたときに、`moved` ブロックがあるか。ないと作り直しになる（should）
- 消えると困るリソースに、`prevent_destroy` や `deletion_protection` があるか（should）
- 要素の増減があるリソースを `count` で作っていないか。途中の要素を消すと、後ろの要素が作り直しになる。`for_each` で済まないか（should）
- 効き方が分かりにくい `count`・`for_each` などに、コメントがあるか（nit）

## バージョンの固定

- `required_version` と `required_providers` で、バージョンの範囲を決めているか（should）
- provider を足すか上げたときに、`.terraform.lock.hcl` も更新しているか（should）
- 外部の module を、バージョンか commit で固定しているか（should）

## 変数と出力

- `variable` に `type` があるか（should）
- 入る値が限られる `variable` に、`validation` があるか（nit）
- 秘密の値を持つ `variable` と `output` に、`sensitive = true` があるか（should）
- `variable` と `output` に `description` があるか（nit）

## セキュリティ

- 秘密の値を、`*.tf` や commit する `*.tfvars` に書いていないか（must）
- state ファイル、`.terraform/`、保存した plan、秘密の値を含む `*.tfvars` を commit していないか。state には `sensitive = true` の値も平文で残る（must）
- データベースや管理用のポートを、`0.0.0.0/0` に開けていないか（must）
- ストレージを、意図せず公開していないか（must）
- IAM の権限で、`*` を必要以上に使っていないか（should）
- 保存するデータの暗号化を切っていないか（should）

## 構成

- 環境ごとに変わる値を、`variable` か環境ごとのファイルへ出しているか（nit）
- module の切り方とディレクトリの置き方が、近くの既存のコードと揃っているか（nit）

置き方の決まりはリポジトリによって違う。CLAUDE.md・AGENTS.md と近くの既存のコードを基準にし、採っていない形を持ち込む指摘はしない。
