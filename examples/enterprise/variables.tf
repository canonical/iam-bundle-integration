variable "istio" {
  description = "The configurations of the Istio application."
  type = object({
    units   = optional(number, 1)
    channel = optional(string, "1.31/stable")
    config  = optional(map(string), {})
  })
  default = {}
}

variable "istio_ingress" {
  description = "The configurations of the Istio Ingress application."
  type = object({
    units   = optional(number, 1)
    channel = optional(string, "1.31/stable")
    config  = optional(map(string), {})
  })
  default = {}
}

variable "certificates" {
  description = "The configurations of the self-signed-certificates application."
  type = object({
    units   = optional(number, 1)
    channel = optional(string, "1/stable")
    base    = optional(string, "ubuntu@22.04")
    config  = optional(map(string), {})
  })
  default = {}
}

variable "postgresql" {
  description = "The configurations of the PostgreSQL application."
  type = object({
    units   = optional(number, 1)
    channel = optional(string, "14/edge")
    base    = optional(string, "ubuntu@22.04")
    config  = optional(map(string), {})
  })
  default = {}
}

variable "hydra" {
  description = "The configurations of the Hydra application."
  type = object({
    name        = optional(string, "hydra")
    units       = optional(number, 1)
    channel     = optional(string, "istio/edge/bysso")
    base        = optional(string, "ubuntu@22.04")
    trust       = optional(bool, true)
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "hydra_sso" {
  description = "The configurations of the second Hydra application used for single sign-on."
  type = object({
    name        = optional(string, "hydra-sso")
    units       = optional(number, 1)
    channel     = optional(string, "istio/edge/bysso")
    base        = optional(string, "ubuntu@22.04")
    trust       = optional(bool, true)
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
    channel     = optional(string, "istio/edge/bysso")
    base        = optional(string, "ubuntu@22.04")
    trust       = optional(bool, true)
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "login_ui" {
  description = "The configurations of the Identity Platform Login UI application."
  type = object({
    name        = optional(string, "login-ui")
    units       = optional(number, 1)
    trust       = optional(bool, true)
    config      = optional(map(string), {})
    channel     = optional(string, "istio/edge/bysso")
    base        = optional(string, "ubuntu@22.04")
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "sso_service" {
  description = "The configurations of the SSO Service application."
  type = object({
    name        = optional(string, "sso-service")
    units       = optional(number, 1)
    channel     = optional(string, "latest/edge/bysso")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "tenant_service" {
  description = "The configurations of the Tenant Service application."
  type = object({
    name        = optional(string, "tenant-service")
    units       = optional(number, 1)
    channel     = optional(string, "latest/edge/bysso")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "hook_service" {
  description = "The configurations of the Hook Service application."
  type = object({
    name        = optional(string, "hook-service")
    units       = optional(number, 1)
    channel     = optional(string, "latest/edge")
    base        = optional(string, "ubuntu@22.04")
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "kratos_external_idp_integrator" {
  description = "The configurations of the Kratos External IdP Integrator application. The IdP credentials are supplied through the github_client_id and github_client_secret variables."
  type = object({
    name        = optional(string, "kratos-external-idp-integrator")
    units       = optional(number, 1)
    channel     = optional(string, "latest/edge")
    base        = optional(string, "ubuntu@22.04")
    trust       = optional(bool, true)
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "enable_github_idp" {
  type        = bool
  default     = false
  description = "Whether to deploy the Kratos External IdP Integrator configured for GitHub."
}

variable "github_client_id" {
  type        = string
  sensitive   = true
  default     = null
  description = "The GitHub OAuth application client ID. Required when enable_github_idp is true."
}

variable "github_client_secret" {
  type        = string
  sensitive   = true
  default     = null
  description = "The GitHub OAuth application client secret. Required when enable_github_idp is true."
}

variable "enable_hook_service" {
  type        = bool
  default     = false
  description = "Whether to deploy Hook Service. Released revisions block waiting for the openfga integration even with authorization disabled, and this example deploys no OpenFGA; enable it once hook-service 1.4.0 is released. Without Hook Service the tokens of the apps do not contain the tenant."
}

variable "enable_smtp_integrator" {
  type        = bool
  default     = false
  description = "Whether to deploy SMTP Integrator for Kratos. Required for verification emails (and thus BYOSSO one-time codes) to be delivered."
}

variable "smtp_integrator" {
  description = "The configurations of the SMTP Integrator application."
  type = object({
    name        = optional(string, "smtp-integrator")
    units       = optional(number, 1)
    channel     = optional(string, "latest/stable")
    base        = optional(string, null)
    config      = optional(map(string), {})
    constraints = optional(string, "")
    revision    = optional(number, null)
  })
  default = {}
}

variable "smtp_password" {
  type        = string
  sensitive   = true
  default     = null
  description = "The SMTP password merged into the smtp-integrator config. Required when enable_smtp_integrator is true and the SMTP server authenticates."
}
