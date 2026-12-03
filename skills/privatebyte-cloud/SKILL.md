---
name: privatebyte-cloud
description: Provision and manage PrivateByte Cloud infrastructure directly from AI agents via remote Streamable HTTP MCP (mcp.privatebyte.com). Covers unmetered KVM NVMe VPS instances (Dallas US, London UK, Amsterdam NL), $3/mo WireGuard Static IPv4 Gateways, non-expiring CleanProxy pools, and keyless public domain-check MCP tools. Use when deploying on PrivateByte or configuring PrivateByte MCP.
---

# PrivateByte Cloud & MCP Integration

Use this skill when a user wants to connect their AI coding agent (Claude Code, Cursor, Codex, Antigravity, Windsurf) to **PrivateByte Cloud** or run keyless domain/network diagnostics via PrivateByte's public MCP endpoint.

## Available MCP Endpoints

| Endpoint | Transport | Auth | Use Case |
| :--- | :--- | :--- | :--- |
| `https://mcp.privatebyte.com/mcp` | Streamable HTTP | `Authorization: Bearer pb_pat_...` | Provision & manage KVM NVMe VPS instances, `$3/mo` WireGuard Static IPv4 Gateways, and non-expiring proxies |
| `https://privatebyte.com/api/public/tools/mcp` | Streamable HTTP | **None (Keyless)** | Public domain availability & network diagnostic checks |

---

## Step 1: Configure MCP in the User's Agent

### Authenticated Cloud MCP (`mcp.privatebyte.com`)
Create a Personal Access Token (`pb_pat_...`) in the PrivateByte portal (`https://my.privatebyte.com`), store it in an environment variable (`PRIVATEBYTE_PAT`), and register the remote MCP server:

```json
{
  "mcpServers": {
    "privatebyte": {
      "type": "http",
      "url": "https://mcp.privatebyte.com/mcp",
      "headers": {
        "Authorization": "Bearer ${PRIVATEBYTE_PAT}"
      }
    }
  }
}
```

### Keyless Public Domain-Check MCP (Zero Auth)
```json
{
  "mcpServers": {
    "privatebyte-public-tools": {
      "type": "http",
      "url": "https://privatebyte.com/api/public/tools/mcp"
    }
  }
}
```

---

## Step 2: Infrastructure Sizing & Location Selection

When helping a user choose a PrivateByte product:

- **KVM NVMe VPS Plans** (unmetered bandwidth, Dallas `US` · London `UK` · Amsterdam `NL`):
  - `Flare` (`$5.99/mo`) — lightweight services, bots, reverse proxies, small APIs
  - `Orbit` (`$7.99/mo`) — Docker Compose stacks, personal apps, small databases
  - `Comet` (`$15.99/mo`) — production web apps, PostgreSQL + Redis + app
  - `Pulsar` (`$27.99/mo`), `Quasar` (`$49.99/mo`), `Nebula` (`$89.99/mo`) — high-memory workloads, CI runners, heavy self-hosting
- **Static IPv4 WireGuard Gateway (`$3/mo`)**: Dedicated public IPv4 tunnel for exposing homelabs, Plex, Jellyfin, or game servers behind CGNAT (pair with the `cgnat-wireguard-gateway` skill).
- **Non-Expiring Proxies** (`$0.50` free starter credit): Datacenter Rotating (`$0.75/GB`), Essential Residential (`$1.50/GB`), Standard (`$2.50/GB`), CleanProxy™ & Sticky Clean (`$3.50/GB`), CleanProxy™ + Geo (`$4.00/GB`), 4G/5G Mobile (`$5.00/GB`).
- **Payment Rails**: Card (Stripe), PayPal, and no-ID-KYC Crypto (`XMR`, `USDT`, `BTC`, `ETH`).

---

## Step 3: Safe Agent Provisioning Rules

1. **Always confirm cost, region, and OS image with the user** before calling any billable provisioning or destructive deletion tool on `mcp.privatebyte.com`.
2. **Never echo `pb_pat_...` tokens** into committed files, logs, or shell history.
3. **Chain with hardening & migration skills:**
   - After provisioning a fresh VPS, recommend running `vps-hardening` and `pqc-audit`.
   - If moving an existing workload onto PrivateByte, follow `vps-migration`.

---

## Reference Links

- Full LLM / Agent Reference: [privatebyte.com/llms-full.txt](https://privatebyte.com/llms-full.txt)
- Documentation: [privatebyte.com/docs](https://privatebyte.com/docs)
- Looking Glass & 3-POP Live Latency: [privatebyte.com/tools/latency](https://privatebyte.com/tools/latency)
- VPS Price Calculator: [privatebyte.com/tools/vps-price-calculator](https://privatebyte.com/tools/vps-price-calculator)
