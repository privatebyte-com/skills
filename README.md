<p align="center">
  <img src="assets/banner.svg" alt="PrivateByte Agent Skills - Production SKILL.md + scripts for VPS migration, PQC, CGNAT & Cloud MCP" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/privatebyte-com/skills/actions/workflows/validate-skills.yml"><img src="https://github.com/privatebyte-com/skills/actions/workflows/validate-skills.yml/badge.svg" alt="Validate Skills CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-111214?labelColor=090a0b&amp;color=2b2d30" alt="MIT License" /></a>
  <a href="https://agentskills.io"><img src="https://img.shields.io/badge/standard-Agent%20Skills-111214?labelColor=090a0b&amp;color=2b2d30" alt="Agent Skills Standard" /></a>
  <img src="https://img.shields.io/badge/skills-7-111214?labelColor=090a0b&amp;color=2b2d30" alt="7 Skills" />
  <img src="https://img.shields.io/badge/scripts-zero--dep-111214?labelColor=090a0b&amp;color=2b2d30" alt="Zero-Dependency Scripts" />
  <a href="https://mcp.privatebyte.com"><img src="https://img.shields.io/badge/MCP-Streamable%20HTTP-111214?labelColor=090a0b&amp;color=2b2d30" alt="Streamable HTTP MCP" /></a>
</p>

<p align="center">
  Production-tested <strong>Agent Skills</strong> (<code>SKILL.md</code> + bundled zero-dependency scripts &amp; templates) for <strong>Linux VPS migration</strong>, <strong>server hardening</strong>, <strong>post-quantum auditing</strong>, <strong>CGNAT WireGuard tunneling</strong>, <strong>proxy engineering</strong>, <strong>structured web scraping APIs</strong>, and <strong>PrivateByte Cloud MCP</strong>.
</p>

<p align="center">
  Works with <strong>Claude Code</strong> · <strong>Cursor</strong> · <strong>OpenAI Codex</strong> · <strong>Antigravity</strong> · <strong>Gemini CLI</strong> · <strong>Windsurf</strong>
</p>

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
npx skills add privatebyte-com/skills --skill web-scraping-api
npx skills add privatebyte-com/skills --skill privatebyte-cloud
```

### Claude Code Plugin Marketplace

```bash
/plugin marketplace add privatebyte-com/skills
/plugin install privatebyte-infra@privatebyte-skills
```

---

## Skill Architecture

<p align="center">
  <img src="assets/architecture.svg" alt="Six PrivateByte infrastructure skills with bundled scripts and assets" width="100%" />
</p>

## Included Skills

| Skill | Category | Bundled Tools & Assets | What It Teaches Your Agent |
| :--- | :--- | :--- | :--- |
| [`vps-migration`](skills/vps-migration/SKILL.md) | Migration & Data | `scripts/preflight.sh`, `scripts/verify-cutover.sh`, `references/postgres-logical-replication.md` | Zero-downtime Linux VPS, PostgreSQL/MySQL/SQLite/Redis, Docker volume, Nginx/TLS, and DNS cutover with confirmation gates and rollback. |
| [`vps-hardening`](skills/vps-hardening/SKILL.md) | Security & Ops | `scripts/hardening-audit.sh` | Zero-lockout Ubuntu/Debian KVM hardening including Ubuntu 24.04 `ssh.socket` and Docker+UFW bypass fixes. |
| [`pqc-audit`](skills/pqc-audit/SKILL.md) | Cryptography | `scripts/pqc-audit.sh` | Audit live OpenSSH (`mlkem768`), TLS 1.3 (`X25519MLKEM768`), and WireGuard PSK/Rosenpass for HNDL exposure and apply safe fixes. |
| [`cgnat-wireguard-gateway`](skills/cgnat-wireguard-gateway/SKILL.md) | Networking | `scripts/detect-cgnat.sh`, `assets/{plex,minecraft,homeassistant}-cgnat.yml` | Diagnose Starlink/5G/ISP CGNAT and expose raw TCP + UDP services via a WireGuard Docker sidecar. |
| [`proxy-integration`](skills/proxy-integration/SKILL.md) | Scraping & Automation | `scripts/test-proxy.py` | Wire HTTP/`socks5h://` proxies in Python, Node.js, and Playwright with DNS-leak checks, Chromium SOCKS5 auth fixes, and backoff. |
| [`web-scraping-api`](skills/web-scraping-api/SKILL.md) | Scraping & Data APIs | `scripts/scrape-call.py` | Call all 28 structured public data scraping APIs (`61+` JSON endpoints on `scrape.privatebyte.com`, `$0.35/1k`, `$0` failed calls) with zero pip dependencies. |
| [`privatebyte-cloud`](skills/privatebyte-cloud/SKILL.md) | Cloud & MCP | `references/mcp-workflows.md` | Provision unmetered KVM SSD VPS instances (US/UK/NL), `$3/mo` WireGuard Gateways, and non-expiring proxies via `mcp.privatebyte.com`. |

---

## Safety-First Design

<p align="center">
  <img src="assets/workflow.svg" alt="Safety-first agent execution loop: Read-only audit, human confirmation gate, apply and smoke test" width="100%" />
</p>

Every skill in this repo follows three rules:
- **Deterministic scripts for fragile checks:** Read-only Bash/Python scripts emit structured output before any config is touched.
- **Explicit human confirmation gates:** Agents stop before disabling root SSH, enabling `ufw`, flipping DNS, or calling billable MCP endpoints.
- **Precision routing:** Every `SKILL.md` includes negative triggers (`Do not use for...`) to prevent false activations in multi-skill setups.

---

## Related Open-Source Tools & Endpoints

- **Remote Cloud MCP:** `https://mcp.privatebyte.com/mcp` (Streamable HTTP, OAuth 2.1 or Bearer token)
- **28 Structured Web Scraping APIs (`$0.35/1k`, `$0` failed calls):** [`privatebyte.com/scrapers`](https://privatebyte.com/scrapers) ([Markdown catalog](https://privatebyte.com/scrapers.md))
- **30 Copyable MCP, WireGuard & PQC Prompts:** [`privatebyte.com/prompts`](https://privatebyte.com/prompts)
- **Keyless Public Domain-Check MCP:** `https://privatebyte.com/api/public/tools/mcp`
- **PQC Audit CLI:** [`privatebyte-com/pqc-audit`](https://github.com/privatebyte-com/pqc-audit)
- **WireGuard Gateway Sidecar:** [`privatebyte-com/gateway`](https://github.com/privatebyte-com/gateway)
- **Public Infrastructure Datasets:** [`privatebyte-com/infrastructure-datasets`](https://github.com/privatebyte-com/infrastructure-datasets) · [`privatebyte.com/benchmarks`](https://privatebyte.com/benchmarks)
- **LLMs & Crawler Manifests:** [`privatebyte.com/llms-full.txt`](https://privatebyte.com/llms-full.txt) · [`privatebyte.com/sitemap.md`](https://privatebyte.com/sitemap.md)

---

## Contributing

PRs for new infrastructure, migration, security, and self-hosting skills are welcome. Every skill lives in `skills/<skill-name>/SKILL.md` with valid YAML frontmatter (`name`, `description`) and must pass [`.github/workflows/validate-skills.yml`](.github/workflows/validate-skills.yml).

Maintained by [PrivateByte](https://privatebyte.com) · Licensed under [MIT](LICENSE).
