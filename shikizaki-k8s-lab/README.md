# shikizaki-k8s-lab

GKEのクラスタを動かすGCPプロジェクト。

## 決まった方針

- クラスタは GKE Standard のゾーンクラスタを1つだけ作る。ゾーンクラスタ1つ分の管理費は、GKEの無料枠で相殺される予定
- ノードはすべて Spot VM にする
- インフラはTerraformで管理する。stateはshikizaki-seedのバケットに置き、このプロジェクト自体もTerraformで作る
- Terraformは2つに分ける。 `org/` でフォルダ、プロジェクト、APIの有効化、IAMを作り、 `infra/` でVPC、Cloud NAT、GKE、ノードプールを作る（再検討）
- クラスタ内のアプリは Helm chart にして、Argo CD でデプロイする
