terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

resource "docker_network" "app" {
  name = "incidentforge-net"
}

resource "docker_volume" "data" {
  for_each = toset(["pgdata", "rabbitdata"])
  name     = "incidentforge-${each.key}"
}
