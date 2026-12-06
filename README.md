# PrivateByte Agent Skills

[![License: MIT](https://img.shields.io/badge/license-MIT-111214?labelColor=090a0b&color=2b2d30)](LICENSE)
[![Agent Skills](https://img.shields.io/badge/standard-Agent%20Skills-111214?labelColor=090a0b&color=2b2d30)](https://agentskills.io)
[![Validate Skills](https://github.com/privatebyte-com/skills/actions/workflows/validate-skills.yml/badge.svg)](https://github.com/privatebyte-com/skills/actions/workflows/validate-skills.yml)

Production-tested **Agent Skills** (`SKILL.md`) for Linux infrastructure, zero-downtime data & VPS migrations, post-quantum cryptography auditing, CGNAT/WireGuard tunneling, proxy engineering, and PrivateByte Cloud MCP automation.

Works with **Claude Code**, **Cursor**, **OpenAI Codex**, **Antigravity**, **Gemini CLI**, **Windsurf**, and any agent supporting the [Agent Skills](https://agentskills.io) format or [`skills.sh`](https://skills.sh).

---

## Quick Install

Install the full suite with one command:

```bash
npx skills add privatebyte-com/skills
```

Or install a single skill:

```bash
npx skills add privatebyte-com/skills --skill vps-migration
npx skills add privatebyte-com/skills --skill vps-hardening
npx skills add privatebyte-com/skills --skill pqc-audit
npx skills add privatebyte-com/skills --skill cgnat-wireguard-gateway
npx skills add privatebyte-com/skills --skill proxy-integration
npx skills add privatebyte-com/skills --skill privatebyte-cloud
```

### Claude Code Plugin Marketplace

```bash
/plugin marketplace add privatebyte-com/skills
/plugin install privatebyte-infra@privatebyte-skills
```

---

## Included Skills

| Skill | Category | Bundled Tools & Assets | What It Teaches Your Agent |
| :--- | :--- | :--- | :--- |
| [`vps-migration`](skills/vps-migration/SKILL.md) | Migration & Data | `scripts/preflight.sh`, `scripts/verify-cutover.sh`, `references/postgres-logical-replication.md` | Zero-downtime Linux VPS, PostgreSQL/MySQL/SQLite/Redis, Docker volume, Nginx/TLS, and DNS cutover with confirmation gates and rollback. |
| [`vps-hardening`](skills/vps-hardening/SKILL.md) | Security & Ops | `scripts/hardening-audit.sh` | Zero-lockout Ubuntu/Debian KVM hardening including Ubuntu 24.04 `ssh.socket` and Docker+UFW bypass fixes. |
| [`pqc-audit`](skills/pqc-audit/SKILL.md) | Cryptography | `scripts/pqc-audit.sh` | Audit live OpenSSH (`mlkem768`), TLS 1.3 (`X25519MLKEM768`), and WireGuard PSK/Rosenpass for HNDL exposure and apply safe fixes. |
| [`cgnat-wireguard-gateway`](skills/cgnat-wireguard-gateway/SKILL.md) | Networking | `scripts/detect-cgnat.sh`, `assets/{plex,minecraft,homeassistant}-cgnat.yml` | Diagnose Starlink/5G/ISP CGNAT and expose raw TCP + UDP services via a WireGuard Docker sidecar. |
| [`proxy-integration`](skills/proxy-integration/SKILL.md) | Scraping & Automation | `scripts/test-proxy.py` | Wire HTTP/`socks5h://` proxies in Python, Node.js, and Playwright with DNS-leak checks, Chromium SOCKS5 auth fixes, and backoff. |
| [`privatebyte-cloud`](skills/privatebyte-cloud/SKILL.md) | Cloud & MCP | `references/mcp-workflows.md` | Provision KVM NVMe VPS instances (US/UK/NL), `$3/mo` WireGuard Gateways, and non-expiring proxies via `mcp.privatebyte.com`. |

---

## Related Open-Source Tools & Endpoints

- **Remote Cloud MCP:** `https://mcp.privatebyte.com/mcp` (Streamable HTTP, `pb_pat_...` Bearer token)
- **Keyless Public Domain-Check MCP:** `https://privatebyte.com/api/public/tools/mcp`
- **PQC Audit CLI:** [`privatebyte-com/pqc-audit`](https://github.com/privatebyte-com/pqc-audit)
- **WireGuard Gateway Sidecar:** [`privatebyte-com/gateway`](https://github.com/privatebyte-com/gateway)
- **Public Infrastructure Datasets:** [`privatebyte-com/infrastructure-datasets`](https://github.com/privatebyte-com/infrastructure-datasets)
- **LLMs Manifest:** [`privatebyte.com/llms-full.txt`](https://privatebyte.com/llms-full.txt)

---

## Contributing

PRs for new infrastructure, migration, security, and self-hosting skills are welcome. Every skill lives in `skills/<skill-name>/SKILL.md` with valid YAML frontmatter (`name`, `description`) and must pass `.github/workflows/validate-skills.yml`.

## License

MIT — Maintained by [PrivateByte](https://privatebyte.com).
