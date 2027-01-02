# Kubernetes Deployment (Helm + GHCR OCI + Flux)

Nawhas.com deploys to Kubernetes using the Helm chart in [`k8s/helm/nawhas/`](./helm/nawhas/) and GitOps reconciliation via Flux CD.

- **Container images:** `ghcr.io/nawhas/api` and `ghcr.io/nawhas/web`
- **OCI Helm chart:** `oci://ghcr.io/nawhas/charts/nawhas`
- **Cluster registrations & SealedSecrets:** `cititech-tech/k8s-cluster` (`flux/apps/nawhas/`)

## Chart Layout

| File | Purpose |
| --- | --- |
| `k8s/helm/nawhas/values.yaml` | Generic chart defaults |
| `k8s/helm/nawhas/values-production.yaml` | Production overrides (merged into release OCI charts) |
| `k8s/helm/nawhas/values-staging.yaml` | Staging overrides (merged into staging OCI charts) |
| `k8s/helm/nawhas/values-preview.yaml` | Ephemeral PR preview overrides (merged into preview OCI charts) |

## Environments & CI/CD Workflows

Each workflow builds images with the built-in `GITHUB_TOKEN`, deep-merges the matching environment values file into the packaged chart's `values.yaml`, and pushes the self-contained OCI chart to GHCR (zero cluster credentials in CI):

| Environment | Workflow | Trigger | Chart Version | Target Namespace |
| --- | --- | --- | --- | --- |
| **Production** (`nawhas.com`) | `.github/workflows/production.deploy.yml` | GitHub Release `vX.Y.Z` or `workflow_dispatch` | `X.Y.Z` | `prod-nawhas` (Flux `>=7.0.0 <8.0.0`) |
| **Staging** (`staging.nawhas.com`) | `.github/workflows/staging.deploy.yml` | Push to `master` or `workflow_dispatch` | `0.0.0-staging.<run>` | `stg-nawhas` |
| **PR Previews** (`pr-<N>.nawhas.com`) | `.github/workflows/integration.deploy.yml` | PR with `preview` label | `0.0.0-pr-<N>-<sha8>` | `nawhas-preview-pr-<N>` (auto-cleaned on close/merge) |

## Local Validation

```bash
helm lint k8s/helm/nawhas
```
