variable "openstack_user_name" {
  default = "rct419"
}

variable "openstack_tenant_name" {
  default = "rct419-MII2027"
}

# Se pasa con TF_VAR_openstack_password
variable "openstack_password" {
  sensitive = true
}

variable "openstack_auth_url" {
  default = "http://192.168.64.50:5000/v3"
}

variable "openstack_domain_name" {
  default = "Default"
}

# Solo se usa cuando la API se alcanza por un túnel SSH (ver tunel.auto.tfvars)
variable "openstack_endpoint_overrides" {
  type    = map(string)
  default = {}
}

variable "openstack_keypair" {
  default = "rct419-key"
}

variable "openstack_network" {
  default = "red-rct419-MII2027"
}

variable "openstack_subnet_cidr" {
  default = "10.0.0.0/24"
}

variable "openstack_pool" {
  default = "public1"
}

variable "openstack_image" {
  default = "Ubuntu Noble 24.04 Master"
}

variable "elk_flavor" {
  description = "Elasticsearch, Logstash y Kibana necesitan memoria"
  default     = "m1.large"
}

variable "minikube_flavor" {
  description = "Minikube pide al menos 2 vCPU y 2 GB"
  default     = "m1.medium"
}

# Versión de docker-elk con Elastic 8 (el plugin de Fluentd habla con Elasticsearch 8)
variable "docker_elk_version" {
  default = "8.2511.1"
}
