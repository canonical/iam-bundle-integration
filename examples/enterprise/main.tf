// ─── Core model ─────────────────────────────────────────────────────────────
resource "juju_model" "core" {
  name = "core"
}

module "istio" {
  source = "git::https://github.com/canonical/istio-k8s-operator//terraform?ref=track/2"

  model_uuid = juju_model.core.uuid
  app_name   = "istio-k8s"

  config  = var.istio.config
  units   = var.istio.units
  channel = var.istio.channel

  depends_on = [juju_model.core]
}

module "istio_ingress" {
  source = "git::https://github.com/canonical/istio-ingress-k8s-operator//terraform?ref=track/2"

  model_uuid = juju_model.core.uuid
  app_name   = "istio-ingress-k8s"

  config  = var.istio_ingress.config
  units   = var.istio_ingress.units
  channel = var.istio_ingress.channel

  depends_on = [juju_model.core, module.istio]
}

module "certificates" {
  source = "github.com/canonical/self-signed-certificates-operator//terraform?ref=rev443"

  model_uuid = juju_model.core.uuid
  app_name   = "self-signed-certificates"

  config  = var.certificates.config
  units   = var.certificates.units
  channel = var.certificates.channel
  base    = var.certificates.base

  depends_on = [juju_model.core]
}

module "postgresql" {
  source = "github.com/canonical/postgresql-k8s-operator//terraform?ref=ef56441"

  model_uuid = juju_model.core.uuid
  app_name   = "postgresql-k8s"

  units = var.postgresql.units
  config = merge({
    plugin_btree_gin_enable = "true"
    plugin_pg_trgm_enable   = "true"
    plugin_uuid_ossp_enable = "true"
  }, var.postgresql.config)
  channel = var.postgresql.channel
  base    = var.postgresql.base

  storage_directives = {
    pgdata = "10G"
  }

  depends_on = [juju_model.core]
}

// ─── IAM model ──────────────────────────────────────────────────────────────
resource "juju_model" "iam" {
  name = "iam"
}

module "iam" {
  source = "../../"
  model  = juju_model.iam.uuid

  postgresql_offer_url    = juju_offer.postgresql.url
  traefik_route_offer_url = juju_offer.istio_ingress_route.url

  hydra = var.hydra
  kratos = merge(var.kratos, {
    config = merge({ enable_verification = "true" }, var.kratos.config)
  })
  login_ui = merge(var.login_ui, {
    config = merge({ byosso_enabled = "true" }, var.login_ui.config)
  })

  enable_kratos_external_idp_integrator = var.enable_github_idp
  kratos_external_idp_integrator = merge(var.kratos_external_idp_integrator, {
    config = var.enable_github_idp ? {
      client_id     = var.github_client_id
      client_secret = var.github_client_secret
      provider      = "github"
      provider_id   = "github"
      scope         = "user:email"
    } : null
  })

  depends_on = [juju_model.iam]
}

module "hydra_sso" {
  source = "github.com/canonical/hydra-operator//terraform?ref=v3.0.2"

  model       = juju_model.iam.uuid
  app_name    = var.hydra_sso.name
  units       = var.hydra_sso.units
  base        = var.hydra_sso.base
  channel     = var.hydra_sso.channel
  constraints = var.hydra_sso.constraints
  revision    = var.hydra_sso.revision

  config = merge({ public_path_prefix = "/sso" }, var.hydra_sso.config)

  depends_on = [juju_model.iam]
}

resource "juju_application" "sso_service" {
  name        = var.sso_service.name
  model_uuid  = juju_model.iam.uuid
  trust       = true
  units       = var.sso_service.units
  constraints = var.sso_service.constraints
  config      = var.sso_service.config

  charm {
    name     = "sso-service"
    channel  = var.sso_service.channel
    base     = var.sso_service.base
    revision = var.sso_service.revision
  }
}

module "tenant_service" {
  source = "github.com/canonical/tenant-service-operator//terraform?ref=v1.1.1"

  model    = juju_model.iam.uuid
  app_name = var.tenant_service.name
  units    = var.tenant_service.units
  base     = var.tenant_service.base
  channel  = var.tenant_service.channel
  revision = var.tenant_service.revision
  config = merge({
    authn_allowed_scope   = "tenant-service"
    authorization_enabled = "false"
  }, var.tenant_service.config)

  depends_on = [juju_model.iam, module.iam]
}

module "hook_service" {
  count  = var.enable_hook_service ? 1 : 0
  source = "github.com/canonical/hook-service-operator//terraform?ref=v1.1.1"

  model    = juju_model.iam.uuid
  app_name = var.hook_service.name
  units    = var.hook_service.units
  base     = var.hook_service.base
  channel  = var.hook_service.channel
  revision = var.hook_service.revision
  config   = merge({ authorization_enabled = "false" }, var.hook_service.config)

  depends_on = [juju_model.iam, module.tenant_service]
}

module "smtp_integrator" {
  count = var.enable_smtp_integrator ? 1 : 0

  source = "github.com/canonical/smtp-integrator-operator//terraform?ref=tf-1.8.0"

  model_uuid  = juju_model.iam.uuid
  app_name    = var.smtp_integrator.name
  units       = var.smtp_integrator.units
  channel     = var.smtp_integrator.channel
  base        = var.smtp_integrator.base
  revision    = var.smtp_integrator.revision
  constraints = var.smtp_integrator.constraints

  # The password is a sensitive variable merged here so terraform plan redacts it.
  config = merge(
    var.smtp_integrator.config,
    var.smtp_password != null ? { password = var.smtp_password } : {},
  )

  depends_on = [juju_model.iam]
}
