terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6.0"
    }
  }
}

provider "docker" {}

resource "docker_image" "nginx" {
  name         = "nginx:latest"
  keep_locally = false
}

resource "docker_container" "nginx_container" {
  image = docker_image.nginx.image_id
  name  = "mon_premier_conteneur"
  ports {
    internal = 80
    external = 8080
  }
  volumes {
host_path      = "${abspath(path.cwd)}/index.html"
container_path = "/usr/share/nginx/html/index.html"
  }
}