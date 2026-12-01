# Lab 06: Despliegue automatizado con Terraform

**Asignatura:** Cloud Computing — Máster en Ingeniería Informática
**Alumno:** Roberto Castillo — rct419@inlumine.ual.es
**Enunciado:** https://ualmtorres.github.io/AsignaturaCloudComputing/Labs/Lab06/index.html

Un proyecto Terraform con dos módulos que despliega en dos nubes: un bucket de Google Cloud Storage con las portadas de dos libros (públicas) y tres máquinas virtuales en OpenStack (MySQL, API de libros en Docker y aplicación web del catálogo en Docker).

Informe: [`Lab06-Roberto-Castillo.pdf`](Lab06-Roberto-Castillo.pdf) (también en [Word](Lab06-Roberto-Castillo.docx)).
Código de partida: carpeta `Mixto` de https://github.com/ualmtorres/terraform-examples

## Estructura

```
lab 06/
├── Lab06-Roberto-Castillo.pdf / .docx
├── terraform/
│   ├── main.tf, variables.tf, versions.tf
│   ├── install_mysql.sh                 # inicialización de la VM de MySQL
│   ├── setup-api-docker.tpl             # Docker + contenedor ualmtorres/books-api:v0
│   ├── setup-app-docker.tpl             # Docker + contenedor ualmtorres/books-app:v0
│   ├── images/                          # portadas que se suben al bucket
│   └── modules/
│       ├── Google-Storage/              # bucket, objetos y permiso público
│       └── OpenStack/                   # grupo de seguridad, 3 instancias, IPs flotantes (submódulo fip/)
└── docs/img/                            # capturas y salidas de terraform
```

## Recursos

| Recurso | Proveedor | Dirección | Estado |
|---|---|---|---|
| Bucket `cc2026-rct419-book-bucket` | Google Cloud Storage | https://storage.googleapis.com/cc2026-rct419-book-bucket | Activo |
| VM `rct419-mysql` | OpenStack | `192.168.71.193` (3306 solo desde la red interna) | Eliminada (cuota para el Lab 07) |
| VM `rct419-book-api` | OpenStack | `http://192.168.71.102/docs` | Eliminada (cuota para el Lab 07) |
| VM `rct419-book-app` | OpenStack | `http://192.168.70.185` | Eliminada (cuota para el Lab 07) |

## Cómo reproducirlo

```bash
cd terraform
# gcp-identity.json: clave JSON de una cuenta de servicio con rol Storage Admin (no se incluye)
export TF_VAR_openstack_user_name=<usuario>
export TF_VAR_openstack_password=<contraseña>
terraform init
terraform plan
terraform apply
```

La API de OpenStack (puerto 5000 y siguientes) no es accesible desde la VPN de la UAL. Para ejecutarlo desde fuera se usa un túnel SSH a través de una VM del proyecto y un `*.auto.tfvars` que apunta los endpoints a `127.0.0.1` (variable `openstack_endpoint_overrides`); desde la red de la universidad no hace falta.
