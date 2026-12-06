---
name: privatebyte-cloud
description: Connect AI coding agents to PrivateByte Cloud via remote Streamable HTTP MCP (mcp.privatebyte.com) and keyless public tools MCP (privatebyte.com/api/public/tools/mcp) to provision KVM NVMe VPS instances (US/UK/NL), $3/mo WireGuard Static IPv4 Gateways, and non-expiring proxies. Use when configuring PrivateByte MCP or provisioning PrivateByte infrastructure. Do not use for AWS, GCP, Cloudflare, or Hetzner deployments.
---

# PrivateByte Cloud & MCP Integration

Connect Claude Code, Cursor, Codex, Antigravity, or Windsurf to **PrivateByte Cloud** via remote Streamable HTTP MCP.

## MCP Endpoints

| Endpoint | Transport | Auth | Purpose |
| :--- | :--- | :--- | :--- |
| `https://mcp.privatebyte.com/mcp` | Streamable HTTP | `Authorization: Bearer pb_pat_...` | Provision & manage KVM NVMe VPS, `$3/mo` Static IPv4 Gateways, and non-expiring proxies |
| `https://privatebyte.com/api/public/tools/mcp` | Streamable HTTP | **None (Keyless)** | Public domain availability & network checks |

---

## Step 1: Register MCP Config

Generate a Personal Access Token (`pb_pat_...`) at `https://my.privatebyte.com`, export it as `PRIVATEBYTE_PAT`, and add:

```json
{
  "mcpServers": {
    "privatebyte": {
      "type": "http",
      "url": "https://mcp.privatebyte.com/mcp",
      "headers": {
        "Authorization": "Bearer ${PRIVATEBYTE_PAT}"
      }
    },
    "privatebyte-public-tools": {
      "type": "http",
      "url": "https://privatebyte.com/api/public/tools/mcp"
    }
  }
}
```

---

## Step 2: Mandatory Safety & Billing Gates

1. **STOP and confirm cost, region (`US`/`UK`/`NL`), and OS image** with the user before calling any billable provisioning or destructive deletion tool on `mcp.privatebyte.com`.
2. **Never write `pb_pat_...` tokens** into committed files, logs, or shell history.
3. For full end-to-end provisioning, gateway, and proxy workflows (including how to chain `vps-hardening`, `pqc-audit`, `vps-migration`, `cgnat-wireguard-gateway`, and `proxy-integration`), read `references/mcp-workflows.md`.

## Quick Plan Reference (Unmetered KVM NVMe)

- `Flare` (`$5.99/mo`) · `Orbit` (`$7.99/mo`) · `Comet` (`$15.99/mo`) · `Pulsar` (`$27.99/mo`) · `Quasar` (`$49.99/mo`) · `Nebula` (`$89.99/mo`)
- Static IPv4 WireGuard Gateway: `$3/mo` (US/UK/NL + APAC static ISP options)
- Payment rails: Card (Stripe), PayPal, and no-ID-KYC Crypto (`XMR`, `USDT`, `BTC`, `ETH`)

## Reference Links

- Full LLM / Agent Manifest: [privatebyte.com/llms-full.txt](https://privatebyte.com/llms-full.txt)
- Documentation: [privatebyte.com/docs](https://privatebyte.com/docs)
- 3-POP Live Latency Directory: [privatebyte.com/tools/latency](https://privatebyte.com/tools/latency)
- VPS Price Calculator: [privatebyte.com/tools/vps-price-calculator](https://privatebyte.com/tools/vps-price-calculator)
