# shikizaki-infra

組織shikizaki-organizationのGCPを管理するリポジトリ。
GCPプロジェクトごとにディレクトリを分ける。

| ディレクトリ | GCPプロジェクト | 役割 |
|---|---|---|
| [shikizaki-seed/](shikizaki-seed/) | shikizaki-seed | Terraformのstateを置く。手で構築する。 |
| [shikizaki-k8s-lab/](shikizaki-k8s-lab/) | shikizaki-k8s-lab | GKEのクラスタを動かす。Terraformで構築する。 |
