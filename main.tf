terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = ">= 3.6.0" 
    }
  }
}

provider "docker" {}

# 1. On télécharge l'image Nginx
resource "docker_image" "nginx" {
  name         = "nginx:latest"
  keep_locally = false
}

# 2. On crée un réseau privé virtuel pour que les conteneurs communiquent entre eux
resource "docker_network" "reseau_jdm" {
  name = "reseau_voitures_jdm"
}

# 3. Serveur Web 1 (Redondance A)
resource "docker_container" "web1" {
  image = docker_image.nginx.image_id
  name  = "web1"
  networks_advanced {
    name = docker_network.reseau_jdm.name
  }
  volumes {
    host_path      = "${abspath(path.cwd)}/index.html"
    container_path = "/usr/share/nginx/html/index.html"
  }
}

# 4. Serveur Web 2 (Redondance B)
resource "docker_container" "web2" {
  image = docker_image.nginx.image_id
  name  = "web2"
  networks_advanced {
    name = docker_network.reseau_jdm.name
  }
  volumes {
    host_path      = "${abspath(path.cwd)}/index.html"
    container_path = "/usr/share/nginx/html/index.html"
  }
}

# 5. Le Load Balancer (Le point d'entrée visible depuis l'extérieur)
resource "docker_container" "load_balancer" {
  image = docker_image.nginx.image_id
  name  = "load_balancer"
  ports {
    internal = 80
    external = 8080
  }
  networks_advanced {
    name = docker_network.reseau_jdm.name
  }
  volumes {
    host_path      = "${abspath(path.cwd)}/nginx.conf"
    container_path = "/etc/nginx/nginx.conf"
  }
}