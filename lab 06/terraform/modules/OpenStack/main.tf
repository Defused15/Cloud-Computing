# Grupo de seguridad para las tres máquinas: SSH y HTTP desde fuera, MySQL solo desde la subred
resource "openstack_networking_secgroup_v2" "lab06" {
  name        = "rct419-lab06"
  description = "Lab 06: SSH, HTTP y MySQL interno"
}

resource "openstack_networking_secgroup_rule_v2" "ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lab06.id
}

resource "openstack_networking_secgroup_rule_v2" "http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lab06.id
}

resource "openstack_networking_secgroup_rule_v2" "mysql" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 3306
  port_range_max    = 3306
  remote_ip_prefix  = var.openstack_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.lab06.id
}

# ---------- MySQL ----------
resource "openstack_compute_instance_v2" "mysql" {
  name            = "rct419-mysql"
  image_name      = var.openstack_image
  flavor_name     = var.openstack_flavor
  key_pair        = var.openstack_keypair
  security_groups = [openstack_networking_secgroup_v2.lab06.name]
  user_data       = file("${path.root}/install_mysql.sh")

  network {
    name = var.openstack_network
  }
}

module "fip_mysql" {
  source      = "./fip"
  instance_id = openstack_compute_instance_v2.mysql.id
  fixed_ip    = openstack_compute_instance_v2.mysql.network.0.fixed_ip_v4
  pool        = var.openstack_pool
}

# Espera 5 minutos a que se configure la instancia MySQL
# para que no falle el contenedor de la API al conectar a la BD
resource "time_sleep" "wait_5_minutes" {
  depends_on      = [openstack_compute_instance_v2.mysql]
  create_duration = "5m"
}

# ---------- API ----------
resource "openstack_compute_instance_v2" "book_api" {
  name            = "rct419-book-api"
  image_name      = var.openstack_image
  flavor_name     = var.openstack_flavor
  key_pair        = var.openstack_keypair
  security_groups = [openstack_networking_secgroup_v2.lab06.name]

  # Plantilla con la IP fija de MySQL (templatefile sustituye al antiguo data "template_file")
  user_data = templatefile("${path.root}/setup-api-docker.tpl", {
    mysql_ip = openstack_compute_instance_v2.mysql.network.0.fixed_ip_v4
  })

  network {
    name = var.openstack_network
  }

  depends_on = [time_sleep.wait_5_minutes]
}

module "fip_api" {
  source      = "./fip"
  instance_id = openstack_compute_instance_v2.book_api.id
  fixed_ip    = openstack_compute_instance_v2.book_api.network.0.fixed_ip_v4
  pool        = var.openstack_pool
}

# ---------- Aplicación ----------
resource "openstack_compute_instance_v2" "book_app" {
  name            = "rct419-book-app"
  image_name      = var.openstack_image
  flavor_name     = var.openstack_flavor
  key_pair        = var.openstack_keypair
  security_groups = [openstack_networking_secgroup_v2.lab06.name]

  user_data = templatefile("${path.root}/setup-app-docker.tpl", {
    book_api_ip = openstack_compute_instance_v2.book_api.network.0.fixed_ip_v4
  })

  network {
    name = var.openstack_network
  }
}

module "fip_app" {
  source      = "./fip"
  instance_id = openstack_compute_instance_v2.book_app.id
  fixed_ip    = openstack_compute_instance_v2.book_app.network.0.fixed_ip_v4
  pool        = var.openstack_pool
}

# ---------- Salidas ----------
output "mysql_ip" {
  value = module.fip_mysql.address
}

output "book_api_url" {
  value = "http://${module.fip_api.address}/docs"
}

output "book_app_url" {
  value = "http://${module.fip_app.address}"
}
