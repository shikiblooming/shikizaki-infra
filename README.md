# shikizaki-infra

組織 shikizaki-organization の GCP を管理するリポジトリ。
GCP プロジェクトごとにディレクトリを分ける。

| ディレクトリ | GCP プロジェクト | 役割 |
|---|---|---|
| [shikizaki-seed/](shikizaki-seed/) | shikizaki-seed | Terraform の state を置く。手で構築する。 |
| [shikizaki-k8s-lab/](shikizaki-k8s-lab/) | shikizaki-k8s-lab | GKE のクラスタを動かす。Terraform で構築する。 |
