// ─── Core cross-model offers ─────────────────────────────────────────────────
resource "juju_offer" "istio_ingress_route" {
  name             = "istio-ingress-route"
  application_name = juju_application.istio_ingress.name
  endpoints        = ["istio-ingress-route"]
  model_uuid       = juju_model.core.uuid
}

resource "juju_offer" "postgresql" {
  name             = "postgresql"
  application_name = module.postgresql.application_name
  endpoints        = ["database"]
  model_uuid       = juju_model.core.uuid
}

resource "juju_offer" "send_ca_certificate" {
  name             = "send-ca-cert"
  application_name = module.certificates.app_name
  endpoints        = ["send-ca-cert"]
  model_uuid       = juju_model.core.uuid
}

// ─── Core model integrations ─────────────────────────────────────────────────
resource "juju_integration" "istio_ingress_config" {
  model_uuid = juju_model.core.uuid
  application {
    name     = juju_application.istio_ingress.name
    endpoint = "istio-ingress-config"
  }
  application {
    name     = juju_application.istio.name
    endpoint = "istio-ingress-config"
  }
}

resource "juju_integration" "istio_ingress_certs" {
  model_uuid = juju_model.core.uuid
  application {
    name     = juju_application.istio_ingress.name
    endpoint = "certificates"
  }
  application {
    name     = module.certificates.app_name
    endpoint = "certificates"
  }
}

// ─── IAM public routes ───────────────────────────────────────────────────────
resource "juju_integration" "hydra_public_route" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.istio_ingress_route.url
  }
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.requires.public-route
  }
}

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

resource "juju_integration" "kratos_public_route" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.istio_ingress_route.url
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.public-route
  }
}

resource "juju_integration" "login_ui_public_route" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.istio_ingress_route.url
  }
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.requires.public-route
  }
}

resource "juju_integration" "sso_service_public_route" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.istio_ingress_route.url
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.public-route
  }
}

// ─── IAM databases ───────────────────────────────────────────────────────────
resource "juju_integration" "hydra_database" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.postgresql.url
  }
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.requires.pg-database
  }
}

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

resource "juju_integration" "kratos_database" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.postgresql.url
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.pg-database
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

resource "juju_integration" "sso_service_database" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.postgresql.url
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.pg-database
  }
}

resource "juju_integration" "hook_service_database" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.postgresql.url
  }
  application {
    name     = module.hook_service.app_name
    endpoint = module.hook_service.requires.pg-database
  }
}

// ─── TLS / CA certificates ───────────────────────────────────────────────────
// Note: hydra does not expose a receive-ca-cert endpoint.
resource "juju_integration" "kratos_ca_cert" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.send_ca_certificate.url
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.receive-ca-cert
  }
}

resource "juju_integration" "login_ui_ca_cert" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.send_ca_certificate.url
  }
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.requires.receive-ca-cert
  }
}

resource "juju_integration" "tenant_service_ca_cert" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.send_ca_certificate.url
  }
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.receive-ca-cert
  }
}

resource "juju_integration" "sso_service_ca_cert" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.send_ca_certificate.url
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.receive-ca-cert
  }
}

resource "juju_integration" "hook_service_ca_cert" {
  model_uuid = juju_model.iam.uuid
  application {
    offer_url = juju_offer.send_ca_certificate.url
  }
  application {
    name     = module.hook_service.app_name
    endpoint = module.hook_service.requires.receive-ca-cert
  }
}

// ─── IAM internal networking ─────────────────────────────────────────────────
resource "juju_integration" "kratos_hydra_endpoint_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.provides.hydra-endpoint-info
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.hydra-endpoint-info
  }
}

resource "juju_integration" "login_ui_hydra_endpoint_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.provides.hydra-endpoint-info
  }
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.requires.hydra-endpoint-info
  }
}

resource "juju_integration" "login_ui_kratos_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.provides.kratos-info
  }
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.requires.kratos-info
  }
}

resource "juju_integration" "tenant_service_kratos_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.provides.kratos-info
  }
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.kratos-info
  }
}

resource "juju_integration" "sso_service_kratos_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.provides.kratos-info
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.kratos-info
  }
}

resource "juju_integration" "kratos_login_ui_endpoint_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.provides.ui-endpoint-info
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.ui-endpoint-info
  }
}

resource "juju_integration" "hydra_login_ui_endpoint_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.provides.ui-endpoint-info
  }
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.requires.ui-endpoint-info
  }
}

// ─── OAuth (Hydra → Tenant Service, SSO Service, Hook Service) ───────────────
resource "juju_integration" "tenant_service_oauth" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.provides.oauth
  }
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.requires.oauth
  }
}

resource "juju_integration" "sso_service_oauth" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.provides.oauth
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.oauth
  }
}

resource "juju_integration" "hook_service_oauth" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra.app_name
    endpoint = module.hydra.provides.oauth
  }
  application {
    name     = module.hook_service.app_name
    endpoint = module.hook_service.requires.oauth
  }
}

// ─── Tenant Service webhooks (Tenant Service → Kratos) ───────────────────────
resource "juju_integration" "tenant_service_kratos_registration_webhook" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.kratos-registration-webhook
  }
  application {
    name     = module.kratos.app_name
    endpoint = "kratos-registration-webhook"
  }
}

resource "juju_integration" "tenant_service_kratos_login_webhook" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.kratos-login-webhook
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.kratos-login-webhook
  }
}

// ─── Tenant Service info (Tenant Service → Login UI, SSO Service, Hook Service) ───
resource "juju_integration" "login_ui_tenant_service_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.tenant-service-info
  }
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.requires.tenant-service-info
  }
}

resource "juju_integration" "sso_service_tenant_service_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.tenant-service-info
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.tenant-service-info
  }
}

resource "juju_integration" "hook_service_tenant_service_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.tenant_service.app_name
    endpoint = module.tenant_service.provides.tenant-service-info
  }
  application {
    name     = module.hook_service.app_name
    endpoint = module.hook_service.requires.tenant-service-info
  }
}

// ─── Hydra token hook (Hook Service → Hydra) ─────────────────────────────────
resource "juju_integration" "hook_service_hydra_token_hook" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hook_service.app_name
    endpoint = module.hook_service.provides.hydra-token-hook
  }
  application {
    name     = module.hydra.app_name
    endpoint = "hydra-token-hook"
  }
}

// ─── Bring Your Own SSO ──────────────────────────────────────────────────────
// The login and consent pages of the second Hydra.
resource "juju_integration" "hydra_sso_ui_endpoint_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.provides.ui-endpoint-info
  }
  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.requires.ui-endpoint-info
  }
}

resource "juju_integration" "sso_service_hydra_endpoint_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.provides.hydra-endpoint-info
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.hydra-endpoint-info
  }
}

// The client of Kratos at the second Hydra, and the provider it makes in Kratos.
resource "juju_integration" "sso_service_byo_sso_client" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.hydra_sso.app_name
    endpoint = module.hydra_sso.provides.oauth
  }
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.requires.byo-sso-client
  }
}

resource "juju_integration" "sso_service_kratos_external_idp" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.provides.kratos-external-idp
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.kratos-external-idp
  }
}

// The address Login UI starts and ends a sign-in at.
resource "juju_integration" "login_ui_sso_service_info" {
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.sso_service.app_name
    endpoint = module.sso_service.provides.sso-service-info
  }
  application {
    name     = module.login_ui.app_name
    endpoint = module.login_ui.requires.sso-service-info
  }
}

// ─── SMTP Integrator → Kratos ────────────────────────────────────────────────
resource "juju_integration" "kratos_smtp" {
  count      = var.enable_smtp_integrator ? 1 : 0
  model_uuid = juju_model.iam.uuid
  application {
    name     = juju_application.smtp_integrator[0].name
    endpoint = "smtp"
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.smtp
  }
}

// ─── Kratos External IdP Integrator → Kratos ─────────────────────────────────
resource "juju_integration" "kratos_external_idp" {
  count      = var.enable_kratos_external_idp_integrator ? 1 : 0
  model_uuid = juju_model.iam.uuid
  application {
    name     = module.kratos_external_idp_integrator[0].app_name
    endpoint = module.kratos_external_idp_integrator[0].provides.kratos-external-idp
  }
  application {
    name     = module.kratos.app_name
    endpoint = module.kratos.requires.kratos-external-idp
  }
}
