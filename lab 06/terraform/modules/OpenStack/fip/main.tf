# IP flotante del pool externo asociada al puerto de la instancia
terraform {
  required_providers {
    openstack = {
      source = "terraform-provider-openstack/openstack"
    }
  }
}

variable "instance_id" { type = string }
variable "fixed_ip" { type = string }
variable "pool" { type = string }

data "openstack_networking_port_v2" "port" {
  device_id = var.instance_id
  fixed_ip  = var.fixed_ip
}

resource "openstack_networking_floatingip_v2" "ip" {
  pool    = var.pool
  port_id = data.openstack_networking_port_v2.port.id
}

output "address" {
  value = openstack_networking_floatingip_v2.ip.address
}
