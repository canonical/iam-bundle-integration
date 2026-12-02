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
| [hook-service](https://charmhub.io/hook-service) | Webhook callbacks on Hydra token events *(optional, see below)* |
| [smtp-integrator](https://charmhub.io/smtp-integrator) | Mail submission for Kratos verification emails *(optional, see below)* |

## Prerequisites

- A Kubernetes cloud with `juju` bootstrapped, with a controller of 3.6.20 or
  later (the Istio charms are for Ubuntu 26.04)
- `terraform` (v1.12+)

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
  Tenant Service, and the optional Hook Service and SMTP Integrator

Cross-model offers (`istio-ingress-route`, `send-ca-cert`, `postgresql`) are
created automatically and consumed by the `iam` model.

Required charm options (kratos `enable_verification`, login-ui `byosso_enabled`,
hydra-sso `public_path_prefix`, the PostgreSQL plugins, tenant-service
`authorization_enabled`/`authn_allowed_scope`) are merged in `main.tf`, so
user-supplied config cannot drop them.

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

### SMTP for verification emails

Kratos runs with `enable_verification=true` (required by the BYOSSO login
flow), so one-time codes are emailed. Without a mail server the codes are
generated but never delivered. Enable the optional `smtp-integrator`:

```hcl
enable_smtp_integrator = true

smtp_integrator = {
  config = {
    host              = "smtp.example.com"
    port              = 587
    user              = "kratos"
    domain            = "example.com"
    transport_security = "starttls"   # port 587 requires STARTTLS
    auth_type         = "plain"
  }
}
```

The password is the sensitive `smtp_password` variable, merged into the
`smtp-integrator` config in `main.tf` so `terraform plan` redacts it:

```shell
export TF_VAR_smtp_password=<password>
```

Kratos sends the mails from its `sender_email` option (`identity@canonical.com`
by default), not from the SMTP `domain`. A server for another domain can refuse
that sender, so set it too when needed:

```hcl
kratos = {
  config = {
    sender_email = "identity@example.com"
  }
}
```

### Hook Service

Hook Service is disabled by default (`enable_hook_service = false`): released
revisions block waiting for the OpenFGA integration even with authorization
disabled, and this example deploys no OpenFGA. Enable it once
[hook-service 1.4.0](https://github.com/canonical/hook-service-operator/pull/219)
is released. Without Hook Service the tokens of the apps do not contain the
tenant.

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
