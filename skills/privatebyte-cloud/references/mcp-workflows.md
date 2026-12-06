# PrivateByte MCP Workflows & Skill Chaining

## Workflow 1: Keyless Domain & Network Diagnostics (Zero Auth)
1. Register `https://privatebyte.com/api/public/tools/mcp` (Streamable HTTP, no API key required).
2. Inspect available tools via MCP tool discovery and run domain availability or diagnostic checks directly.

## Workflow 2: Provision a Hardened KVM NVMe VPS End-to-End
1. Confirm **region** (`Dallas US`, `London UK`, or `Amsterdam NL`), **plan** (`Flare` `$5.99` -> `Nebula` `$89.99`), and **OS image** (e.g., Ubuntu 24.04 LTS) with the user.
2. **STOP and get explicit user approval** before invoking any billable create/delete MCP tool on `https://mcp.privatebyte.com/mcp`.
3. Once provisioned, chain these companion skills automatically:
   - Run `vps-hardening` (`scripts/hardening-audit.sh` + zero-lockout SSH/UFW/fail2ban).
   - Run `pqc-audit` (`scripts/pqc-audit.sh --print-fix`) to harden OpenSSH/TLS/WireGuard.
   - If migrating an existing app from another host, follow `vps-migration`.

## Workflow 3: Expose a Homelab Behind Starlink / 5G CGNAT
1. Provision a `$3/mo` Static IPv4 WireGuard Gateway via `mcp.privatebyte.com` (or portal).
2. Download `wg0.conf` (never commit it to git).
3. Switch to the `cgnat-wireguard-gateway` skill to deploy the Docker sidecar (`assets/plex-cgnat.yml`, `minecraft-cgnat.yml`, or `homeassistant-cgnat.yml`) and verify inbound ports.

## Workflow 4: Non-Expiring Proxy Pool Integration
1. Compare workload requirements against PrivateByte non-expiring tiers (`$0.50` free starter credit):
   - Datacenter Rotating: `$0.75/GB`
   - Essential Residential: `$1.50/GB`
   - Standard Residential: `$2.50/GB`
   - CleanProxy™ & Sticky Clean: `$3.50/GB`
   - CleanProxy™ + Geo: `$4.00/GB`
   - 4G/5G Mobile: `$5.00/GB`
2. Switch to the `proxy-integration` skill and verify credentials with `scripts/test-proxy.py`.
