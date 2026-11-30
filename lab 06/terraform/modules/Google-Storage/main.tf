# Bucket para las portadas de los libros
resource "google_storage_bucket" "book_bucket" {
  name          = "${var.gcp_project}-${var.gcp_bucket_name}"
  location      = upper(var.gcp_region)
  force_destroy = true

  # Las ACL por objeto (google_storage_object_access_control) necesitan el acceso detallado
  uniform_bucket_level_access = false

  labels = {
    owner = var.gcp_username
    lab   = "lab06"
  }
}

# Una imagen por objeto; source se indica desde la raíz del proyecto
resource "google_storage_bucket_object" "portada" {
  for_each     = var.imagenes
  name         = each.key
  bucket       = google_storage_bucket.book_bucket.name
  source       = "${path.root}/images/${each.value}"
  content_type = "image/jpeg"
}

# Lectura pública de cada imagen
resource "google_storage_object_access_control" "publica" {
  for_each = google_storage_bucket_object.portada
  bucket   = google_storage_bucket.book_bucket.name
  object   = each.value.output_name
  role     = "READER"
  entity   = "allUsers"
}

output "bucket_url" {
  value = "https://storage.googleapis.com/${google_storage_bucket.book_bucket.name}"
}

output "imagenes" {
  value = [for o in google_storage_bucket_object.portada : "https://storage.googleapis.com/${o.bucket}/${o.output_name}"]
}
