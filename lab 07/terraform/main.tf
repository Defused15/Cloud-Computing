resource "openstack_networking_secgroup_v2" "lab07" {
  name        = "rct419-lab07"
  description = "SSH, Kibana y Elasticsearch para el Lab 07"
}

resource "openstack_networking_secgroup_rule_v2" "ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lab07.id
}

resource "openstack_networking_secgroup_rule_v2" "kibana" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 5601
  port_range_max    = 5601
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lab07.id
}

resource "openstack_networking_secgroup_rule_v2" "elasticsearch" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 9200
  port_range_max    = 9200
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lab07.id
}

# Servidor de logs: Elasticsearch + Logstash + Kibana con Docker Compose
resource "openstack_compute_instance_v2" "elk" {
  name            = "rct419-elk"
  image_name      = var.openstack_image
  flavor_name     = var.elk_flavor
  key_pair        = var.openstack_keypair
  security_groups = ["default", openstack_networking_secgroup_v2.lab07.name]
  network {
    name = var.openstack_network
  }
  user_data = templatefile("${path.module}/install-elk.sh", {
    docker_elk_version = var.docker_elk_version
  })
}

# Puerto de la VM en la red del proyecto, para asociarle la IP flotante
data "openstack_networking_port_v2" "elk" {
  device_id  = openstack_compute_instance_v2.elk.id
  network_id = openstack_compute_instance_v2.elk.network[0].uuid
}

resource "openstack_networking_floatingip_v2" "elk" {
  pool    = var.openstack_pool
  port_id = data.openstack_networking_port_v2.elk.id
}

# Clúster Kubernetes de un nodo con Minikube
resource "openstack_compute_instance_v2" "minikube" {
  name            = "rct419-minikube"
  image_name      = var.openstack_image
  flavor_name     = var.minikube_flavor
  key_pair        = var.openstack_keypair
  security_groups = ["default", openstack_networking_secgroup_v2.lab07.name]
  network {
    name = var.openstack_network
  }
  user_data = file("${path.module}/install-minikube.sh")
}

# Puerto de la VM en la red del proyecto, para asociarle la IP flotante
data "openstack_networking_port_v2" "minikube" {
  device_id  = openstack_compute_instance_v2.minikube.id
  network_id = openstack_compute_instance_v2.minikube.network[0].uuid
}

resource "openstack_networking_floatingip_v2" "minikube" {
  pool    = var.openstack_pool
  port_id = data.openstack_networking_port_v2.minikube.id
}

output "elk_ip_privada" {
  value = openstack_compute_instance_v2.elk.access_ip_v4
}

output "kibana_url" {
  value = "http://${openstack_networking_floatingip_v2.elk.address}:5601"
}

output "elasticsearch_url" {
  value = "http://${openstack_networking_floatingip_v2.elk.address}:9200"
}

output "minikube_ip" {
  value = openstack_networking_floatingip_v2.minikube.address
}
