provider "openstack" {
  user_name   = var.openstack_user_name
  tenant_name = var.openstack_tenant_name
  password    = var.openstack_password
  auth_url    = var.openstack_auth_url
  domain_name = var.openstack_domain_name

  # La API no es accesible desde la VPN: si se usa un túnel SSH se redirigen aquí los endpoints
  endpoint_overrides = var.openstack_endpoint_overrides
}
