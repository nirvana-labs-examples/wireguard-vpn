output "vm_public_ip" {
  description = "Public IP of the WireGuard server"
  value       = nirvana_compute_vm.wireguard.public_ip
}

output "vm_private_ip" {
  description = "Private IP of the WireGuard server"
  value       = nirvana_compute_vm.wireguard.private_ip
}

output "wireguard_endpoint" {
  description = "WireGuard endpoint for client configuration"
  value       = "${nirvana_compute_vm.wireguard.public_ip}:${var.wireguard_port}"
}

output "ssh_command" {
  description = "SSH command to connect to the server"
  value       = "ssh ubuntu@${nirvana_compute_vm.wireguard.public_ip}"
}

output "vpc_id" {
  description = "VPC ID"
  value       = nirvana_networking_vpc.wireguard.id
}
