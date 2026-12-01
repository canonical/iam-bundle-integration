variable "certificates" {
  description = "The configurations of the self-signed-certificates application."
  type = object({
    channel = optional(string, "1/stable")
    base    = optional(string, "ubuntu@24.04")
    config  = optional(map(string), {})
  })
  default = {}
}

variable "istio" {
  description = "The configurations of the Istio control plane application."
  type = object({
    name     = optional(string, "istio-k8s")
    units    = optional(number, 1)
    channel  = optional(string, "1.31/stable")
    base     = optional(string, "ubuntu@26.04")
    config   = optional(map(string), {})
    revision = optional(number, null)
  })
  default = {}
}

variable "istio_ingress" {
  description = "The configurations of the Istio ingress gateway application."
  type = object({
    name     = optional(string, "istio-ingress-k8s")
    units    = optional(number, 1)
    channel  = optional(string, "1.31/stable")
    base     = optional(string, "ubuntu@26.04")
    config   = optional(map(string), {})
    revision = optional(number, null)
  })
  default = {}
}

variable "postgresql" {
  description = "The configurations of the PostgreSQL application."
  type = object({
    units   = optional(number, 1)
    channel = optional(string, "14/edge")
    base    = optional(string, "ubuntu@22.04")
    config  = optional(map(string), { profile = "testing" })
  })
  default = {}
}

variable "hydra" {
  description = "The configurations of the Hydra application."
  type = object({
    name        = optional(string, "hydra")
    units       = optional(number, 1)
    channel     = optional(string, "istio/edge")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "hydra_sso" {
  description = "The configurations of the second Hydra application, which serves the SSO connections."
  type = object({
    name        = optional(string, "hydra-sso")
    units       = optional(number, 1)
    channel     = optional(string, "istio/edge")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "kratos" {
  description = "The configurations of the Kratos application."
  type = object({
    name        = optional(string, "kratos")
    units       = optional(number, 1)
    channel     = optional(string, "istio/edge")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
    resources   = optional(map(string), {})
  })
  default = {}
}

variable "login_ui" {
  description = "The configurations of the Login UI application."
  type = object({
    name        = optional(string, "login-ui")
    units       = optional(number, 1)
    channel     = optional(string, "istio/edge")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "tenant_service" {
  description = "The configurations of the tenant-service application."
  type = object({
    name      = optional(string, "tenant-service")
    units     = optional(number, 1)
    channel   = optional(string, "latest/edge")
    base      = optional(string, "ubuntu@22.04")
    config    = optional(map(string), {})
    revision  = optional(number, null)
    resources = optional(map(string), {})
  })
  default = {}
}

variable "sso_service" {
  description = "The configurations of the sso-service application."
  type = object({
    name      = optional(string, "sso-service")
    units     = optional(number, 1)
    channel   = optional(string, "latest/edge")
    base      = optional(string, "ubuntu@22.04")
    config    = optional(map(string), {})
    revision  = optional(number, null)
    resources = optional(map(string), {})
  })
  default = {}
}

variable "hook_service" {
  description = "The configurations of the hook-service application."
  type = object({
    name     = optional(string, "hook-service")
    units    = optional(number, 1)
    channel  = optional(string, "latest/edge")
    base     = optional(string, "ubuntu@22.04")
    config   = optional(map(string), {})
    revision = optional(number, null)
  })
  default = {}
}

variable "enable_smtp_integrator" {
  type        = bool
  default     = false
  description = "Whether to deploy SMTP Integrator"
}

variable "smtp_integrator" {
  description = "The configurations of the SMTP Integrator application."
  type = object({
    name     = optional(string, "smtp-integrator")
    units    = optional(number, 1)
    channel  = optional(string, "latest/stable")
    base     = optional(string, "ubuntu@22.04")
    config   = optional(map(string), {})
    revision = optional(number, null)
  })
  default = {}
}

variable "enable_kratos_external_idp_integrator" {
  type        = bool
  default     = false
  description = "Whether to deploy Kratos External IdP Integrator"
}

variable "kratos_external_idp_integrator" {
  description = "The configurations of the Kratos External IdP Integrator application."
  type = object({
    name    = optional(string, "kratos-external-idp-integrator")
    units   = optional(number, 1)
    channel = optional(string, "latest/edge")
    base    = optional(string, "ubuntu@22.04")
    config = optional(object({
      client_id : string
      client_secret : string
      issuer_url : optional(string, "")
      provider : string
      provider_id : string
      scope : optional(string, "profile email address phone")
      microsoft_tenant_id : optional(string, "")
      apple_team_id : optional(string, "")
      apple_private_key_id : optional(string, "")
      apple_private_key : optional(string, "")
    }))
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}
