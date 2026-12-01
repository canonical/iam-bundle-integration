// ─── Core model ─────────────────────────────────────────────────────────────
resource "juju_model" "core" {
  name = "core"
}

module "certificates" {
  source = "github.com/canonical/self-signed-certificates-operator//terraform?ref=rev739"

  model_uuid = juju_model.core.uuid
  app_name   = "self-signed-certificates"

  config  = var.certificates.config
  channel = var.certificates.channel
  base    = var.certificates.base

  depends_on = [juju_model.core]
}

// The modules of the Istio charms do not support the Juju provider 2.x.
resource "juju_application" "istio" {
  name       = var.istio.name
  model_uuid = juju_model.core.uuid
  trust      = true
  units      = var.istio.units
  config     = var.istio.config

  charm {
    name     = "istio-k8s"
    channel  = var.istio.channel
    base     = var.istio.base
    revision = var.istio.revision
  }

  depends_on = [juju_model.core]
}

resource "juju_application" "istio_ingress" {
  name       = var.istio_ingress.name
  model_uuid = juju_model.core.uuid
  trust      = true
  units      = var.istio_ingress.units
  config     = var.istio_ingress.config

  charm {
    name     = "istio-ingress-k8s"
    channel  = var.istio_ingress.channel
    base     = var.istio_ingress.base
    revision = var.istio_ingress.revision
  }

  depends_on = [juju_model.core, juju_application.istio, module.certificates]
}

module "postgresql" {
  source = "github.com/canonical/postgresql-k8s-operator//terraform?ref=v16/1.246.0"

  juju_model = juju_model.core.uuid
  app_name   = "postgresql-k8s"

  units   = var.postgresql.units
  config  = var.postgresql.config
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

module "hydra" {
  source = "github.com/canonical/hydra-operator//terraform?ref=track/istio"

  model       = juju_model.iam.uuid
  app_name    = var.hydra.name
  units       = var.hydra.units
  base        = var.hydra.base
  channel     = var.hydra.channel
  constraints = var.hydra.constraints
  revision    = var.hydra.revision
  config      = var.hydra.config

  depends_on = [juju_model.iam]
}

// The second Hydra: the one OIDC provider of Kratos that stands for every
// SSO connection. SSO Service is its login and consent provider.
module "hydra_sso" {
  source = "github.com/canonical/hydra-operator//terraform?ref=track/istio"

  model       = juju_model.iam.uuid
  app_name    = var.hydra_sso.name
  units       = var.hydra_sso.units
  base        = var.hydra_sso.base
  channel     = var.hydra_sso.channel
  constraints = var.hydra_sso.constraints
  revision    = var.hydra_sso.revision

  // Both Hydras are on the hostname of the one gateway.
  config = merge(var.hydra_sso.config, {
    public_path_prefix = "/sso"
  })

  depends_on = [juju_model.iam]
}

module "kratos" {
  source = "github.com/canonical/kratos-operator//terraform?ref=track/istio"

  model       = juju_model.iam.uuid
  app_name    = var.kratos.name
  units       = var.kratos.units
  base        = var.kratos.base
  channel     = var.kratos.channel
  constraints = var.kratos.constraints
  revision    = var.kratos.revision
  resources   = var.kratos.resources

  // Login UI does not start the feature without verified addresses.
  config = merge(var.kratos.config, {
    enable_verification = "true"
  })

  depends_on = [juju_model.iam]
}

module "login_ui" {
  source = "github.com/canonical/identity-platform-login-ui-operator//terraform?ref=track/istio"

  model       = juju_model.iam.uuid
  app_name    = var.login_ui.name
  units       = var.login_ui.units
  base        = var.login_ui.base
  channel     = var.login_ui.channel
  constraints = var.login_ui.constraints
  revision    = var.login_ui.revision

  // The switch of the feature: Login UI tells Kratos over ui-endpoint-info.
  config = merge(var.login_ui.config, {
    byosso_enabled = "true"
  })

  depends_on = [juju_model.iam, module.hydra, module.kratos]
}

module "tenant_service" {
  source = "github.com/canonical/tenant-service-operator//terraform?ref=v1.2.0"

  model     = juju_model.iam.uuid
  app_name  = var.tenant_service.name
  units     = var.tenant_service.units
  base      = var.tenant_service.base
  channel   = var.tenant_service.channel
  revision  = var.tenant_service.revision
  resources = var.tenant_service.resources

  // SSO Service asks for the allowed scope, which it gets over
  // tenant-service-info, and authorization is not the service's own anymore.
  config = merge(var.tenant_service.config, {
    authn_allowed_scope   = "tenant-service"
    authorization_enabled = "false"
  })

  depends_on = [juju_model.iam, module.kratos]
}

module "sso_service" {
  source = "github.com/canonical/sso-service-operator//terraform?ref=v0.1.0"

  model     = juju_model.iam.uuid
  app_name  = var.sso_service.name
  units     = var.sso_service.units
  base      = var.sso_service.base
  channel   = var.sso_service.channel
  revision  = var.sso_service.revision
  resources = var.sso_service.resources
  config    = var.sso_service.config

  depends_on = [juju_model.iam, module.hydra_sso, module.tenant_service]
}

module "hook_service" {
  source = "github.com/canonical/hook-service-operator//terraform?ref=v1.4.0"

  model    = juju_model.iam.uuid
  app_name = var.hook_service.name
  units    = var.hook_service.units
  base     = var.hook_service.base
  channel  = var.hook_service.channel
  revision = var.hook_service.revision

  // Authorization needs OpenFGA, which this plan does not deploy.
  config = merge({
    authorization_enabled = "false"
  }, var.hook_service.config)

  depends_on = [juju_model.iam, module.tenant_service]
}

// SMTP Integrator (optional). Its module does not support the Juju provider 2.x.
resource "juju_application" "smtp_integrator" {
  count = var.enable_smtp_integrator ? 1 : 0

  name       = var.smtp_integrator.name
  model_uuid = juju_model.iam.uuid
  units      = var.smtp_integrator.units
  config     = var.smtp_integrator.config

  charm {
    name     = "smtp-integrator"
    channel  = var.smtp_integrator.channel
    base     = var.smtp_integrator.base
    revision = var.smtp_integrator.revision
  }

  depends_on = [juju_model.iam]
}

// Kratos External IdP Integrator (optional)
module "kratos_external_idp_integrator" {
  count  = var.enable_kratos_external_idp_integrator ? 1 : 0
  source = "github.com/canonical/kratos-external-idp-integrator//terraform?ref=v2.1.0"

  model       = juju_model.iam.uuid
  app_name    = var.kratos_external_idp_integrator.name
  units       = var.kratos_external_idp_integrator.units
  base        = var.kratos_external_idp_integrator.base
  channel     = var.kratos_external_idp_integrator.channel
  constraints = var.kratos_external_idp_integrator.constraints
  revision    = var.kratos_external_idp_integrator.revision
  config      = var.kratos_external_idp_integrator.config

  depends_on = [juju_model.iam, module.kratos]
}
