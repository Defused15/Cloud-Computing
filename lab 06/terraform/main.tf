module "Google-Storage" {
  source = "./modules/Google-Storage"
}

module "OpenStack" {
  source              = "./modules/OpenStack"
  openstack_user_name = var.openstack_user_name
  openstack_password  = var.openstack_password
  openstack_auth_url  = var.openstack_auth_url

  openstack_endpoint_overrides = var.openstack_endpoint_overrides
}

output "bucket_url" {
  value = module.Google-Storage.bucket_url
}

output "imagenes" {
  value = module.Google-Storage.imagenes
}

output "mysql_ip" {
  value = module.OpenStack.mysql_ip
}

output "book_api_url" {
  value = module.OpenStack.book_api_url
}

output "book_app_url" {
  value = module.OpenStack.book_app_url
}
