# Lab 07: Uso de sidecars en Kubernetes

**Asignatura:** Cloud Computing — Máster en Ingeniería Informática
**Alumno:** Roberto Castillo — rct419@inlumine.ual.es
**Tutorial:** https://ualmtorres.github.io/SeminarioKubernetesSidecars/

Un pod con dos contenedores: `cite-generator` escribe una cita célebre cada 30 segundos en `/var/log/app.log`, y el sidecar `fluentd` lee ese fichero desde un volumen compartido y lo envía a un servidor ELK. Las citas se consultan en Kibana con la vista de datos `Citas` (`logstash-*`).

El servidor ELK y el clúster Minikube son dos VMs de OpenStack creadas con Terraform.

Informe: [`Lab07-Roberto-Castillo.pdf`](Lab07-Roberto-Castillo.pdf) (también en [Word](Lab07-Roberto-Castillo.docx)).

## Estructura

```
lab 07/
├── Lab07-Roberto-Castillo.pdf / .docx
├── terraform/
│   ├── versions.tf / variables.tf / main.tf   # grupo de seguridad, VM de ELK, VM de Minikube e IPs flotantes
│   ├── install-elk.sh                         # cloud-init: Docker + docker-elk 8.2511.1 (Elastic 8.19)
│   └── install-minikube.sh                    # cloud-init: Docker + kubectl + Minikube
├── k8s/
│   ├── 00-sidecar-en-pod.yaml                 # ejemplo básico (nginx + busybox)
│   ├── 01-elk-secret.yaml                     # usuario y contraseña de Elasticsearch
│   ├── 02-fluentd-configmap.yaml              # fluent.conf
│   └── 03-multi-container-pod.yaml            # generador de citas + sidecar Fluentd
└── docs/img/                                  # capturas y salidas de los comandos
```

## Cambios respecto al tutorial

- El ConfigMap se llama `fluentd-config` (el tutorial lo crea como `fluentd-conf-configmap` y el pod monta `fluentd-config`) y su clave es `fluent.conf`, que es el fichero que busca la imagen de Fluentd.
- `api.quotable.io` ya no resuelve en DNS; se usa `https://dummyjson.com/quotes/random`.
- docker-elk se fija en Elastic 8 para que el plugin de Elasticsearch de Fluentd pueda escribir, y se añade `suppress_type_name true`.
- Las credenciales de Elasticsearch van en un Secret y `fluent.conf` las lee de variables de entorno.

## Cómo reproducirlo

```bash
cd terraform
export TF_VAR_openstack_password=********
terraform init && terraform apply

# En la VM de Minikube (IP de la salida minikube_ip), con la IP privada de ELK en 03-multi-container-pod.yaml
kubectl apply -f 00-sidecar-en-pod.yaml
kubectl apply -f 01-elk-secret.yaml -f 02-fluentd-configmap.yaml -f 03-multi-container-pod.yaml
kubectl exec -t multi-container-pod --container cite-generator -- cat /var/log/app.log

# Kibana (con la VPN de la UAL solo se alcanza el puerto 22)
ssh -L 5601:localhost:5601 ubuntu@<ip-elk>   # http://localhost:5601, usuario elastic
```

## Recursos

| Recurso | Plataforma | Dirección | Estado |
|---|---|---|---|
| VM `rct419-elk` (m1.large, ELK) | OpenStack | `192.168.70.139` (Kibana en el puerto 5601) | En marcha |
| VM `rct419-minikube` (m1.medium, Minikube) | OpenStack | `192.168.70.128` | En marcha |
