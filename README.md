# shikizaki-infra

組織shikizaki-organizationのGCPを管理するリポジトリ。
GCPプロジェクトごとにディレクトリを分ける。
特定のプロジェクトに属さない、組織や請求先アカウント単位のリソースは `organization/` に置く。

| ディレクトリ | GCPプロジェクト | 役割 |
|---|---|---|
| [organization/](organization/) | shikizaki-admin | 予算など、組織や請求先アカウント単位のリソースを管理する。管理用プロジェクトもここで作る。Terraformで構築する。 |
| [shikizaki-seed/](shikizaki-seed/) | shikizaki-seed | Terraformのstateを置く。手で構築する。 |
| [shikizaki-k8s-lab/](shikizaki-k8s-lab/) | shikizaki-k8s-lab | GKEのクラスタを動かす。Terraformで構築する。 |
