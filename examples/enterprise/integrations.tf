// ─── Core cross-model offers ─────────────────────────────────────────────────
resource "juju_offer" "istio_ingress_route" {
  name             = "istio-ingress-route"
  application_name = module.istio_ingress.app_name
  endpoints        = ["istio-ingress-route"]
  model_uuid       = juju_model.core.uuid
}

resource "juju_offer" "postgresql" {
  name             = "postgresql"
  application_name = module.postgresql.app_name
  endpoints        = ["database"]
  model_uuid       = juju_model.core.uuid
}

// ─── Core model integrations ─────────────────────────────────────────────────
resource "juju_integration" "istio_ingress_certs" {
  application {
    name     = module.istio_ingress.app_name
    endpoint = "certificates"
  }

  application {
    name     = module.certificates.app_name
    endpoint = module.certificates.provides.certificates
  }
  model_uuid = juju_model.core.uuid
}

resource "juju_integration" "istio_ingress_config" {
  application {
    name     = module.istio.app_name
    endpoint = "istio-ingress-config"
  }

  application {
    name     = module.istio_ingress.app_name
    endpoint = "istio-ingress-config"
  }
  model_uuid = juju_model.core.uuid
}

// ─── IAM public routes ───────────────────────────────────────────────────────
// hydra, kratos and login-ui routes are managed by the iam module.
resource "juju_integration" "hydra_sso_public_route" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = juju_offer.istio_ingress_route.url
  }

  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.requires.public-route
  }
}

resource "juju_integration" "sso_service_public_route" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = juju_offer.istio_ingress_route.url
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "public-route"
  }
}

// ─── IAM databases ───────────────────────────────────────────────────────────
// hydra and kratos databases are managed by the iam module.
resource "juju_integration" "hydra_sso_database" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = juju_offer.postgresql.url
  }

  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.requires.pg-database
  }
}

resource "juju_integration" "sso_service_database" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = juju_offer.postgresql.url
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "pg-database"
  }
}

resource "juju_integration" "tenant_service_database" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = juju_offer.postgresql.url
  }

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.pg-database
  }
}

resource "juju_integration" "hook_service_database" {
  count      = var.enable_hook_service ? 1 : 0
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = juju_offer.postgresql.url
  }

  application {
    name     = module.hook_service[0].app_name
    endpoint = module.hook_service[0].requires.pg-database
  }
}

// ─── TLS / CA certificates ───────────────────────────────────────────────────
resource "juju_integration" "kratos_ca_cert" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = module.certificates.offers["send-ca-cert"].url
  }

  application {
    name     = var.kratos.name
    endpoint = "receive-ca-cert"
  }

  depends_on = [module.iam]
}

resource "juju_integration" "login_ui_ca_cert" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = module.certificates.offers["send-ca-cert"].url
  }

  application {
    name     = var.login_ui.name
    endpoint = "receive-ca-cert"
  }

  depends_on = [module.iam]
}

resource "juju_integration" "sso_service_ca_cert" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = module.certificates.offers["send-ca-cert"].url
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "receive-ca-cert"
  }
}

resource "juju_integration" "tenant_service_ca_cert" {
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = module.certificates.offers["send-ca-cert"].url
  }

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.receive-ca-cert
  }
}

resource "juju_integration" "hook_service_ca_cert" {
  count      = var.enable_hook_service ? 1 : 0
  model_uuid = juju_model.iam.uuid

  application {
    offer_url = module.certificates.offers["send-ca-cert"].url
  }

  application {
    name     = module.hook_service[0].app_name
    endpoint = module.hook_service[0].requires.receive-ca-cert
  }
}

// ─── Tenant service ──────────────────────────────────────────────────────────
resource "juju_integration" "tenant_service_kratos_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = var.kratos.name
    endpoint = "kratos-info"
  }

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.kratos-info
  }

  depends_on = [module.iam]
}

resource "juju_integration" "tenant_service_oauth" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = var.hydra.name
    endpoint = "oauth"
  }

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.oauth
  }

  depends_on = [module.iam]
}

resource "juju_integration" "tenant_service_kratos_registration_webhook" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.kratos-registration-webhook
  }

  application {
    name     = var.kratos.name
    endpoint = "kratos-registration-webhook"
  }

  depends_on = [module.iam]
}

resource "juju_integration" "login_ui_tenant_service_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.tenant-service-info
  }

  application {
    name     = var.login_ui.name
    endpoint = "tenant-service-info"
  }

  depends_on = [module.iam]
}

// ─── Hook service ────────────────────────────────────────────────────────────
resource "juju_integration" "hook_service_oauth" {
  count      = var.enable_hook_service ? 1 : 0
  model_uuid = juju_model.iam.uuid

  application {
    name     = var.hydra.name
    endpoint = "oauth"
  }

  application {
    name     = module.hook_service[0].app_name
    endpoint = module.hook_service[0].requires.oauth
  }

  depends_on = [module.iam]
}

resource "juju_integration" "hook_service_tenant_service_info" {
  count      = var.enable_hook_service ? 1 : 0
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.tenant-service-info
  }

  application {
    name     = module.hook_service[0].app_name
    endpoint = module.hook_service[0].requires.tenant-service-info
  }
}

resource "juju_integration" "hydra_token_hook" {
  count      = var.enable_hook_service ? 1 : 0
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.hook_service[0].app_name
    endpoint = module.hook_service[0].provides.hydra-token-hook
  }

  application {
    name     = var.hydra.name
    endpoint = "hydra-token-hook"
  }

  depends_on = [module.iam]
}

// ─── SSO service ─────────────────────────────────────────────────────────────
resource "juju_integration" "sso_service_kratos_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = var.kratos.name
    endpoint = "kratos-info"
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "kratos-info"
  }

  depends_on = [module.iam]
}

resource "juju_integration" "sso_service_oauth" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = var.hydra.name
    endpoint = "oauth"
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "oauth"
  }

  depends_on = [module.iam]
}

resource "juju_integration" "sso_service_tenant_service_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.tenant-service-info
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "tenant-service-info"
  }
}

resource "juju_integration" "sso_service_byo_sso_client" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.provides.oauth
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "byo-sso-client"
  }
}

resource "juju_integration" "sso_service_hydra_endpoint_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.provides.hydra-endpoint-info
  }

  application {
    name     = juju_application.sso_service.name
    endpoint = "hydra-endpoint-info"
  }
}

resource "juju_integration" "hydra_sso_ui_endpoint_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = juju_application.sso_service.name
    endpoint = "ui-endpoint-info"
  }

  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.requires.ui-endpoint-info
  }
}

resource "juju_integration" "kratos_sso_external_idp" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = juju_application.sso_service.name
    endpoint = "kratos-external-idp"
  }

  application {
    name     = var.kratos.name
    endpoint = "kratos-external-idp"
  }

  depends_on = [module.iam]
}

resource "juju_integration" "login_ui_sso_service_info" {
  model_uuid = juju_model.iam.uuid

  application {
    name     = juju_application.sso_service.name
    endpoint = "sso-service-info"
  }

  application {
    name     = var.login_ui.name
    endpoint = "sso-service-info"
  }

  depends_on = [module.iam]
}

// ─── SMTP ────────────────────────────────────────────────────────────────────
resource "juju_integration" "kratos_smtp" {
  count = var.enable_smtp_integrator ? 1 : 0

  model_uuid = juju_model.iam.uuid

  application {
    name     = module.smtp_integrator[0].app_name
    endpoint = module.smtp_integrator[0].provides.smtp.endpoint
  }

  application {
    name     = var.kratos.name
    endpoint = "smtp"
  }

  depends_on = [module.iam]
}
