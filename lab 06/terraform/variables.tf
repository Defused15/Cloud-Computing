# Valores sensibles: se pasan como variables de entorno (TF_VAR_...) y no se guardan en el código
variable "openstack_user_name" {
  description = "Usuario de OpenStack"
  type        = string
  default     = "rct419"
}

variable "openstack_password" {
  description = "Contraseña de OpenStack (export TF_VAR_openstack_password=...)"
  type        = string
  sensitive   = true
}

variable "openstack_auth_url" {
  description = "Endpoint de Keystone"
  type        = string
  default     = "http://192.168.64.50:5000/v3"
}

variable "openstack_endpoint_overrides" {
  description = "Endpoints alternativos (túnel SSH)"
  type        = map(string)
  default     = {}
}
