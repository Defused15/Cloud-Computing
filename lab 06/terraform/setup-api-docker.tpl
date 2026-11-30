#!/bin/bash

echo "Instalando Docker"

apt-get update
apt-get install -y ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" > /etc/apt/sources.list.d/docker.list
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
systemctl enable --now docker
usermod -aG docker ubuntu

# Contenedor de la API: puerto 80 de la VM -> 3000 del contenedor
docker run -d --name books-api --restart unless-stopped \
  -p 80:3000 \
  -e TUTORIAL_HOST=${mysql_ip} \
  -e TUTORIAL_PORT=3306 \
  -e TUTORIAL_USER=sg \
  -e TUTORIAL_PASSWORD=my_password \
  -e TUTORIAL_DATABASE=SG \
  ualmtorres/books-api:v0

exit 0
