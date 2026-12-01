terraform {
  required_providers {
    juju = {
      source  = "juju/juju"
      version = "~> 2.0"
    }
  }

  required_version = ">= 1.6.6"
}

provider "juju" {}
