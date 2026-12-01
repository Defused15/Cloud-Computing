terraform {
  required_version = ">= 1.5"
  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 3.0"
    }
  }
}

provider "openstack" {
  user_name          = var.openstack_user_name
  tenant_name        = var.openstack_tenant_name
  password           = var.openstack_password
  auth_url           = var.openstack_auth_url
  domain_name        = var.openstack_domain_name
  endpoint_overrides = var.openstack_endpoint_overrides
}
