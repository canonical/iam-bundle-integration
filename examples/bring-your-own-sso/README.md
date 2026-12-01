# Bring Your Own SSO Example

This Terraform plan deploys the Identity Platform with **Bring Your Own SSO**
across two Juju models (`core` and `iam`). With it, a tenant can bind its own
OIDC identity provider, and the members of the tenant sign in with that
provider.

It is the [multitenancy example](../multitenancy/README.md) behind Istio and
without OpenFGA, plus two applications:

| Application | Charm | Role |
|---|---|---|
| `sso-service` | [sso-service](https://charmhub.io/sso-service) | Keeps the SSO connections and the sign-in policies of the tenants, and signs the users in at the identity providers |
| `hydra-sso` | [hydra](https://charmhub.io/hydra) | A second Hydra. It is the only OIDC provider that Kratos knows for SSO sign-in, and `sso-service` is its login and consent provider |

The feature has one switch, `byosso_enabled` of Login UI. The plan sets it, and
the other options that the feature needs:

| Application | Option | Value |
|---|---|---|
| `login-ui` | `byosso_enabled` | `true` |
| `kratos` | `enable_verification` | `true` |
| `hydra-sso` | `public_path_prefix` | `/sso` |
| `tenant-service` | `authn_allowed_scope` | `tenant-service` |
| `tenant-service` | `authorization_enabled` | `false` |

Hook Service puts the tenant of a sign-in in the tokens of the apps. The plan
deploys it with `authorization_enabled` as `false`, because the authorization of
Hook Service needs OpenFGA.

## Prerequisites

- `microk8s` (v1.25.0+) with the DNS, storage and MetalLB add-ons enabled, and
  no other Istio in the cluster
- `juju` bootstrapped against MicroK8s, with a controller of 3.6.20 or later (the
  Istio charms are for Ubuntu 26.04)
- `terraform` (v1.6.6+)

## Deploy

```shell
cd examples/bring-your-own-sso
terraform init
terraform apply
```

The plan creates two Juju models:

- **`core`** — shared infrastructure: self-signed-certificates, Istio, the Istio
  ingress gateway, PostgreSQL
- **`iam`** — identity services: Hydra, Hydra for SSO, Kratos, Login UI, Tenant
  Service, SSO Service, Hook Service

Cross-model offers are created automatically so the `iam` model can consume
the database, CA certificate, and ingress route from `core`.

Watch the deployment until every application is active:

```shell
watch -n 1 juju status -m iam --relations
```

Every public endpoint is on the one hostname of the gateway: `sso-service` and
Login UI share cookies.

## Configuration

Create a `.tfvars` file to adjust channels, revisions, or charm config, and pass
it with `-var-file`. The gateway serves its load balancer's address. To give it
a hostname, add:

```hcl
istio_ingress = {
  config = {
    external_hostname = "iam.example.com"
  }
}
```

Kratos sends verification and recovery codes by mail. Without a mail server, a
user can sign in only when the identity provider sends `email_verified`. To give
Kratos a mail server, add:

```hcl
enable_smtp_integrator = true

smtp_integrator = {
  config = {
    host               = "smtp.example.com"
    port               = "587"
    transport_security = "starttls"
    auth_type          = "plain"
    user               = "<user>"
    password           = "<password>"
  }
}

kratos = {
  config = {
    sender_email = "identity@example.com"
  }
}
```

To enable an external IdP (e.g. Google), which is not bound to a tenant, add:

```hcl
enable_kratos_external_idp_integrator = true

kratos_external_idp_integrator = {
  config = {
    client_id     = "<client-id>"
    client_secret = "<client-secret>"
    provider      = "google"
    provider_id   = "google"
  }
}
```

## Add an SSO connection

Create a tenant, and a secret with the client secret that the identity provider
gave you:

```shell
juju run -m iam tenant-service/0 create-tenant name=example
juju add-secret -m iam example-idp client-secret=<client-secret>
juju grant-secret -m iam example-idp sso-service
```

Create the connection with the id of the tenant and the id of the secret. The
answer has the `id` of the connection and the `redirectUri` to register at the
identity provider:

```shell
juju run -m iam sso-service/0 create-connection tenant-id=<tenant-id> \
  label="Example" issuer=https://idp.example.com \
  client-id=<client-id> client-secret-id=<secret-id>
```

A new connection is a draft. After the registration, open the URL that this
action answers and sign in with it, to test the connection:

```shell
juju run -m iam sso-service/0 test-connection tenant-id=<tenant-id> \
  connection-id=<connection-id>
```

Bind the domain of the users, and turn the sign-in on for the tenant. With
`auto-join`, a user of the domain becomes a member at the first sign-in:

```shell
juju run -m iam sso-service/0 set-domains tenant-id=<tenant-id> \
  domains=example.com
juju run -m iam sso-service/0 set-policy tenant-id=<tenant-id> \
  enforcement=optional bindings=<connection-id> auto-join=true
```

## Tear down

```shell
terraform destroy
```

Do not destroy the `core` model with `--force`. Istio then leaves its CNI plugin
on the nodes, and no new pod starts in the cluster.
