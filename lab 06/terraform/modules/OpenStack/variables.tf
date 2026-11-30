variable "openstack_user_name" {
  description = "Usuario en OpenStack"
  type        = string
}

variable "openstack_tenant_name" {
  description = "Proyecto en OpenStack"
  type        = string
  default     = "rct419-MII2027"
}

variable "openstack_password" {
  description = "Contraseña en OpenStack"
  type        = string
  sensitive   = true
}

variable "openstack_keypair" {
  description = "Par de claves en OpenStack"
  type        = string
  default     = "rct419-key"
}

variable "openstack_auth_url" {
  description = "Endpoint de Keystone"
  type        = string
  default     = "http://192.168.64.50:5000/v3"
}

variable "openstack_domain_name" {
  description = "Dominio de usuario y proyecto"
  type        = string
  default     = "Default"
}

variable "openstack_network" {
  description = "Red del proyecto"
  type        = string
  default     = "red-rct419-MII2027"
}

variable "openstack_subnet_cidr" {
  description = "Rango de la subred del proyecto (acceso interno a MySQL)"
  type        = string
  default     = "10.0.0.0/24"
}

variable "openstack_pool" {
  description = "Pool de IPs flotantes"
  type        = string
  default     = "public1"
}

variable "openstack_image" {
  description = "Imagen de las instancias"
  type        = string
  default     = "Ubuntu Noble 24.04 Master"
}

variable "openstack_flavor" {
  description = "Sabor de las instancias"
  type        = string
  default     = "m1.small"
}

variable "openstack_endpoint_overrides" {
  description = "Endpoints alternativos (p. ej. a través de un túnel SSH); vacío = los del catálogo"
  type        = map(string)
  default     = {}
}
