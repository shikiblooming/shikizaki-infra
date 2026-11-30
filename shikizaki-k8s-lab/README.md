# shikizaki-k8s-lab

GKE のクラスタを動かす GCP プロジェクト。

## 決まった方針

- クラスタは GKE Standard のゾーンクラスタを1つだけ作る。ゾーンクラスタ1つ分の管理費は、GKE の無料枠で相殺される予定
- ノードはすべて Spot VM にする
- インフラは Terraform で管理する。state は shikizaki-seed のバケットに置き、このプロジェクト自体も Terraform で作る
- Terraform は2つに分ける。`org/` でフォルダ、プロジェクト、API の有効化、IAM を作り、`infra/` で VPC、Cloud NAT、GKE、ノードプールを作る（再検討）
- クラスタ内のアプリは Helm chart にして、Argo CD でデプロイする
