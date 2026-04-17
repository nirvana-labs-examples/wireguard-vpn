terraform {
  required_providers {
    nirvana = {
      source = "nirvana-labs/nirvana"
    }
  }
}

provider "nirvana" {}

# VPC for WireGuard VPN
resource "nirvana_networking_vpc" "wireguard" {
  name        = var.vpc_name
  region      = var.region
  project_id  = var.project_id
  subnet_name = "${var.vpc_name}-subnet"
  tags        = var.tags
}

# Firewall rule - SSH access
resource "nirvana_networking_firewall_rule" "wireguard_ssh" {
  vpc_id              = nirvana_networking_vpc.wireguard.id
  name                = "wireguard-ssh"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.wireguard.subnet.cidr
  destination_ports   = ["22"]
  tags                = var.tags
}

# Firewall rule - WireGuard VPN (UDP)
resource "nirvana_networking_firewall_rule" "wireguard_vpn" {
  vpc_id              = nirvana_networking_vpc.wireguard.id
  name                = "wireguard-vpn"
  protocol            = "udp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.wireguard.subnet.cidr
  destination_ports   = [var.wireguard_port]
  tags                = var.tags
}

# WireGuard VPN Server
resource "nirvana_compute_vm" "wireguard" {
  name              = var.vm_name
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.wireguard.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}
