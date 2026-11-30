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

# Contenedor de la aplicación: puerto 80 de la VM -> 80 del contenedor
docker run -d --name books-app --restart unless-stopped \
  -p 80:80 \
  -e BOOK_API_HOST=${book_api_ip} \
  ualmtorres/books-app:v0

exit 0
