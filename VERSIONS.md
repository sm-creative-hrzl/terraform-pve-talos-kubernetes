# Version tracking

Edit the **Target** column when you want a bump, then ask Claude: *"apply VERSIONS.md"*.
Claude updates the files in **Where to change**, checks compatibility (release notes, chart `values.schema.json`, support matrices) and adjusts values files for breaking changes.

Last reviewed: 2026-12-11

## Components

| Component | Current (in repo) | Target (edit me) | Latest stable seen | Where to change |
|---|---|---|---|---|
| Talos Linux / ISO | v1.14.7 | v1.14.7 | v1.14.8 | `variables-talos.tf` (`talos_version`), `input.tfvars`, ISO on Proxmox |
| Kubernetes | v1.36.8 | v1.36.8 | v1.37.4 | `variables-talos.tf` (`kubernetes_version`) |
| Cilium (chart) | 1.20.5 | 1.20.5 | 1.20.5 | `variables-kubernetes.tf`, `management/cilium/values.yaml.tftpl` |
| MetalLB (chart) | 0.16.2 | 0.16.2 | 0.16.2 | `variables-kubernetes.tf`, `management/metallb/values.yaml` |
| Traefik (chart) | 43.2.0 | 43.2.0 | 43.2.0 | `variables-kubernetes.tf`, `management/traefik/values.yaml` |
| cert-manager (chart) | v1.21.3 | v1.21.3 | v1.21.3 | `variables-kubernetes.tf`, `management/cert-manager/values.yaml` |
| Sealed Secrets (chart) | 2.22.0 | 2.22.0 | 2.22.0 | `variables-kubernetes.tf`, `management/sealed-secrets/values.yaml` |
| Argo CD (chart) | 10.20.9 | 10.20.9 | 10.20.9 | `variables-kubernetes.tf`, `management/argocd/values.yaml` |
| terraform-provider-talos | ~> 0.12 | ~> 0.12 | 0.12.0 | `providers.tf`, `modules/talos-cluster/main.tf` |
| pve-vm module | v1.0.0 | v1.0.0 | v2.1.1 | `resources-pve-vm.tf` (`ref=`) |

## Compatibility constraints

- Talos 1.14 supports Kubernetes 1.33–1.37.
- Cilium 1.20 is e2e-tested on Kubernetes 1.33–1.36; cert-manager 1.21 is tested on 1.33–1.36. Kubernetes is therefore pinned to 1.36.x. 1.37 is untested by both.
- Traefik chart 43 needs Kubernetes >= 1.30. Its values schema is strict, so unknown keys fail `helm install`.
- Fresh deploys can jump versions. On an **existing** cluster upgrade Talos and Cilium one minor at a time.
- Helm does not upgrade CRDs on its own for Traefik. Apply the CRDs first (see the chart README "Upgrading").

## Image (ISO)

- `pve-vm-module` v2.1.1 gets `iso_file_name` from `resources-pve-vm.tf` and looks for `<iso_datastore_id>:iso/talos-<talos_version>-nocloud-amd64.iso` (e.g. `talos-v1.14.7-nocloud-amd64.iso`). The ISO on Proxmox must have exactly that name.

## Notes per upgrade

- Traefik 33 → 43: `service.type` → `service.spec.type`; `ports.web.redirectTo` → `ports.web.http.redirections.entryPoint`; `ports.websecure.tls` → `ports.websecure.http.tls`; `metrics.prometheus` key removed (on by default). Already applied.
- MetalLB 0.14 → 0.16: `frrk8s.enabled: false` added (L2 only). Speakers briefly cannot gossip during rollout (memberlist key change).
- Cilium 1.16 → 1.20: no value changes needed. Removed kube-proxy-replacement overrides (`nodePort.enabled`, `hostPort`, `externalIPs`) if you ever add them.
- cert-manager 1.16 → 1.21: no value changes needed.
- Talos 1.14: default installer comes from Image Factory. If the node install pulls fail, set `machine.install.image = factory.talos.dev/nocloud-installer/<schematic>:v1.14.7`.

## Release sources

- Talos: https://github.com/siderolabs/talos/releases · support matrix: https://docs.siderolabs.com/talos/v1.14/getting-started/support-matrix
- Kubernetes: https://github.com/kubernetes/kubernetes/releases
- Cilium: https://github.com/cilium/cilium/releases · upgrade notes: https://docs.cilium.io/en/stable/operations/upgrade/
- MetalLB: https://metallb.universe.tf/release-notes/
- Traefik chart: https://github.com/traefik/traefik-helm-chart/releases
- cert-manager: https://cert-manager.io/docs/releases/
- Talos TF provider: https://github.com/siderolabs/terraform-provider-talos/releases
