# Enterprise Example

This Terraform plan deploys the Identity Platform in an **enterprise** topology
across two Juju models (`core` and `iam`), mirroring a production deployment.

On top of the standard IAM stack it adds single sign-on, multitenancy, webhook
extensibility:

| Charm | Role |
|---|---|
| [istio-k8s](https://charmhub.io/istio-k8s) / [istio-ingress-k8s](https://charmhub.io/istio-ingress-k8s) | Service mesh and ingress |
| [self-signed-certificates](https://charmhub.io/self-signed-certificates) | TLS certificates |
| [postgresql-k8s](https://charmhub.io/postgresql-k8s) | Shared database |
| [hydra](https://charmhub.io/hydra) ×2 (`hydra`, `hydra-sso`) | OAuth2/OIDC server; the second instance serves SSO flows under `/sso` |
| [kratos](https://charmhub.io/kratos) | Identity management |
| [identity-platform-login-ui](https://charmhub.io/identity-platform-login-ui) | Login UI with `byosso_enabled` |
| [sso-service](https://charmhub.io/sso-service) | Bring-your-own SSO orchestration |
| [tenant-service](https://charmhub.io/tenant-service) | Tenant lifecycle and per-tenant tokens |
| [hook-service](https://charmhub.io/hook-service) | Webhook callbacks on Hydra token events |

## Prerequisites

- A Kubernetes cloud with `juju` bootstrapped, with a controller of 3.6.20 or
  later (the Istio charms are for Ubuntu 26.04)
- `terraform` (v1.6.6+)

## Deploy

```shell
cd examples/enterprise
terraform init
terraform apply
```

The plan creates two Juju models:

- **`core`** — shared infrastructure: Istio, Istio Ingress, Self-signed
  Certificates, PostgreSQL
- **`iam`** — identity services: Hydra, Hydra SSO, Kratos, Login UI, SSO Service,
  Tenant Service, Hook Service

Cross-model offers (`istio-ingress-route`, `send-ca-cert`, `postgresql`) are
created automatically and consumed by the `iam` model.

## Configuration

### GitHub external IdP

GitHub OAuth credentials are sensitive and must be passed at apply time, e.g.
via environment variables:

```shell
export TF_VAR_enable_github_idp=true
export TF_VAR_github_client_id=<client-id>
export TF_VAR_github_client_secret=<client-secret>
terraform apply
```

### Istio Ingress hostname

Set the public hostname through the `istio_ingress` variable:

```hcl
istio_ingress = {
  config = {
    external_hostname = "iam.example.com"
  }
}
```

## Tear down

```shell
terraform destroy
```

Do not destroy the `core` model with `--force`. Istio then leaves its CNI plugin
on the nodes, and no new pod starts in the cluster.
