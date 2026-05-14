<div align="center">
  <a href="https://nirvanalabs.io">
    <img src="https://nirvanalabs.io/brand-kit/logo/nirvana-logo-color-black-text.svg" alt="Nirvana Labs" width="320" />
  </a>

  [Sign Up](https://nirvanalabs.io/sign-up) · [Docs](https://docs.nirvanalabs.io) · [API](https://docs.nirvanalabs.io/api) · [Examples](https://github.com/nirvana-labs-examples) · [Terraform](https://registry.terraform.io/providers/nirvana-labs/nirvana/latest) · [TypeScript SDK](https://www.npmjs.com/package/@nirvana-labs/nirvana) · [Go SDK](https://github.com/Nirvana-Labs/nirvana-go) · [CLI](https://github.com/nirvana-labs/nirvana-cli) · [MCP](https://www.npmjs.com/package/@nirvana-labs/nirvana-mcp)
</div>

---

# WireGuard VPN on Nirvana Labs

Terraform & Ansible example for deploying a WireGuard VPN server on Nirvana Labs.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    WireGuard VPN Server                     │
│  ┌───────────────────────────────────────────────────────┐  │
│  │                    Single VM                          │  │
│  │  ┌─────────────────┐    ┌─────────────────────────┐   │  │
│  │  │   WireGuard     │    │   NAT / IP Forwarding   │   │  │
│  │  │   UDP :51820    │───▶│   Internet Access       │   │  │
│  │  └─────────────────┘    └─────────────────────────┘   │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┼───────────────┐
              ▼               ▼               ▼
         ┌────────┐      ┌────────┐      ┌────────┐
         │Client 1│      │Client 2│      │Client 3│
         │10.10.0.2│     │10.10.0.3│     │10.10.0.4│
         └────────┘      └────────┘      └────────┘
```

- **WireGuard**: Modern, fast VPN using state-of-the-art cryptography
- **NAT/Masquerade**: Routes client traffic through the VPN server
- **QR Codes**: Easy mobile client setup with QR code generation

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- [Nirvana Labs API Key](https://console.nirvanalabs.io)
- SSH key pair

## Quick Start

### 1. Configure Terraform

```bash
cd terraform

cat > terraform.tfvars << EOF
project_id     = "your-project-id"
ssh_public_key = "ssh-ed25519 AAAA... user@host"
EOF

export NIRVANA_LABS_API_KEY="your-api-key"
```

### 2. Deploy Infrastructure

```bash
terraform init
terraform apply
```

### 3. Generate Ansible Inventory

```bash
cd ..
chmod +x scripts/generate-inventory.sh
./scripts/generate-inventory.sh
```

### 4. Run Ansible Playbook

```bash
cd ansible
ansible-playbook playbook.yml
```

### 5. Get Client Configuration

```bash
# Copy client config to your machine
scp ubuntu@<SERVER_IP>:/etc/wireguard/client1.conf ./

# Or display QR code for mobile app
ssh ubuntu@<SERVER_IP> "sudo cat /etc/wireguard/client1_qr.txt"
```

## Client Setup

### macOS / Windows / Linux

1. Install [WireGuard](https://www.wireguard.com/install/)
2. Import the `client1.conf` file
3. Activate the tunnel

### iOS / Android

1. Install WireGuard from App Store / Play Store
2. Scan the QR code displayed by: `ssh ubuntu@<SERVER_IP> "sudo cat /etc/wireguard/client1_qr.txt"`
3. Activate the tunnel

## Configuration

### Ansible Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `wireguard_port` | `51820` | WireGuard UDP port |
| `wireguard_network` | `10.10.0.0/24` | VPN network CIDR |
| `wireguard_server_ip` | `10.10.0.1` | Server IP in VPN network |
| `wireguard_dns` | `1.1.1.1, 8.8.8.8` | DNS servers for clients |
| `client_count` | `3` | Number of client configs to generate |

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `instance_type` | `n1-standard-2` | VM instance type |
| `boot_volume_size` | `32` | Boot volume size in GB |
| `wireguard_port` | `51820` | WireGuard UDP port |

## Adding More Clients

SSH into the server and generate additional client configs:

```bash
# Generate new keypair
wg genkey | sudo tee /etc/wireguard/client4_private.key | wg pubkey | sudo tee /etc/wireguard/client4_public.key

# Add peer to server config (edit /etc/wireguard/wg0.conf)
# Then restart WireGuard
sudo systemctl restart wg-quick@wg0
```

## Ports

| Port | Protocol | Service |
|------|----------|---------|
| 22 | TCP | SSH |
| 51820 | UDP | WireGuard VPN |

## Verify VPN Connection

After connecting, verify your traffic is routed through the VPN:

```bash
# Check your public IP (should show VPN server IP)
curl ifconfig.me

# Check WireGuard status on server
sudo wg show
```

## Cleanup

```bash
cd terraform
terraform destroy
```

## Security Notes

- Client private keys are stored in `/etc/wireguard/` on the server
- After distributing client configs, consider removing private keys from server
- Each client has a unique keypair for secure identification
- WireGuard uses modern cryptography: Curve25519, ChaCha20, Poly1305, BLAKE2s

## Resources

- [WireGuard Documentation](https://www.wireguard.com/)
- [WireGuard Quick Start](https://www.wireguard.com/quickstart/)
- [Nirvana Labs Documentation](https://docs.nirvanalabs.io)

## License

Apache 2.0 — see [LICENSE](LICENSE.md).
