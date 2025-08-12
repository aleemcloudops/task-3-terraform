terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

resource "docker_network" "curd_network" {
  name = "curd_network"
}

resource "docker_image" "backend" {
  name = "curd-backend:latest"
  build {
    context = "${path.module}/backend"
  }
}

resource "docker_container" "backend" {
  name    = "backend"
  image   = docker_image.backend.image_id
  restart = "always"

  networks_advanced {
    name    = docker_network.curd_network.name
    aliases = ["backend"]
  }

  ports {
    internal = 5000
    external = 5000
  }

  volumes {
    host_path      = abspath("${path.module}/backend/data") # ✅ FIXED
    container_path = "/app/data"
  }
}

resource "docker_image" "frontend" {
  name = "curd-frontend:latest"
  build {
    context = "${path.module}/frontend"
  }
}

resource "docker_container" "frontend" {
  name    = "frontend"
  image   = docker_image.frontend.image_id
  restart = "always"

  networks_advanced {
    name    = docker_network.curd_network.name
    aliases = ["frontend"]
  }

  ports {
    internal = 3000
    external = 3000
  }
}
