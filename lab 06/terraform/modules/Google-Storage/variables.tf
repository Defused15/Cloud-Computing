variable "gcp_username" {
  description = "Usuario en GCP"
  type        = string
  default     = "rct419"
}

variable "gcp_project" {
  description = "Proyecto en GCP"
  type        = string
  default     = "cc2026-rct419"
}

variable "gcp_bucket_name" {
  description = "Nombre del bucket (se le antepone el proyecto para que sea único)"
  type        = string
  default     = "book-bucket"
}

variable "gcp_region" {
  description = "Región del bucket"
  type        = string
  default     = "europe-west1"
}

variable "imagenes" {
  description = "Objeto del bucket => archivo de la carpeta images"
  type        = map(string)
  default = {
    una_historia_de_espana         = "una_historia_de_espana.jpg"
    el_enigma_de_la_habitacion_622 = "el_enigma_de_la_habitacion_622.jpg"
  }
}
