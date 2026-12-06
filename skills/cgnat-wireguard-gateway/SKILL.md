---
name: cgnat-wireguard-gateway
description: Diagnose Starlink, 5G Home Internet, or fiber ISP CGNAT and expose self-hosted TCP/UDP services (Plex, Jellyfin, Home Assistant, Minecraft, Valheim, reverse proxies) via a WireGuard Docker sidecar with a dedicated public IPv4. Use when router port forwarding fails behind CGNAT or setting up a WireGuard ingress tunnel. Do not use for site-to-site corporate mesh VPNs or HTTP-only Cloudflare Tunnel setups.
---

# Bypassing CGNAT with a WireGuard Docker Sidecar

Use this skill when port forwarding fails behind ISP CGNAT (Starlink, T-Mobile 5G Home Internet, JioFiber, Vodafone DS-Lite, apartment/fiber ISPs) and the user needs **raw inbound TCP + UDP** without modifying host routing tables.

## Workflow

1. **Detect CGNAT** with the bundled read-only script `scripts/detect-cgnat.sh --json`.
2. **Choose tunnel termination**: either the user's own public VPS (`iptables`/`nftables` DNAT) or a turnkey Static IPv4 WireGuard Gateway (e.g., [PrivateByte Gateway ($3/mo)](https://privatebyte.com/gateway)).
3. **Copy and adapt a bundled Compose template** from `assets/`:
   - `assets/plex-cgnat.yml` (Direct-play Plex `TCP 32400`)
   - `assets/minecraft-cgnat.yml` (Minecraft Java `TCP 25565`)
   - `assets/homeassistant-cgnat.yml` (Home Assistant `TCP 8123` + optional LAN access)
4. **Verify handshake, egress IP, and external port reachability** before finishing.

---

## Step 1: Confirm CGNAT

Run the bundled detector:
```bash
bash scripts/detect-cgnat.sh --json
```
Also ask the user to check their router's WAN IP. If the router WAN IP is in `100.64.0.0/10`, `10.0.0.0/8`, or does not match `public_ip`, the connection is behind CGNAT.
- Carrier reference (185 ISPs): [privatebyte.com/research/isp-cgnat-index](https://privatebyte.com/research/isp-cgnat-index)
- Browser checker: [privatebyte.com/tools/cgnat-checker](https://privatebyte.com/tools/cgnat-checker)

---

## Step 2: Critical Sidecar & `wg0.conf` Footguns

Avoid the 4 most common mistakes when generating `docker-compose.yml` + `wg0.conf`:

1. **Missing `PersistentKeepalive = 25`:** Required under `[Peer]` in `wg0.conf` behind CGNAT; without it, ISP NAT drops the UDP mapping after ~30–120s of idle time and inbound connections silently die.
2. **Putting `ports:` on the `app` service:** Docker rejects `ports:` when `network_mode: "service:gateway"` is set. If local LAN access is also needed, declare `ports:` on the `gateway` service instead (see `assets/homeassistant-cgnat.yml`).
3. **MTU blackholing on Starlink / 5G cellular:** If TLS handshakes stall or large media streams hang, set `MTU = 1380` (or `1280`) under `[Interface]` in `wg0.conf`.
4. **Missing `src_valid_mark=1`:** Required in `sysctls:` on the `gateway` container for `wg-quick` policy routing (`AllowedIPs = 0.0.0.0/0`).

---

## Step 3: Verify Tunnel & Inbound Port

```bash
# 1. Active WireGuard handshake (< 2 min) and non-zero rx/tx counters
docker compose exec gateway wg show

# 2. Egress IP matches the dedicated gateway public IPv4
docker compose exec gateway curl -4 -fsS https://ifconfig.me && echo
```

Confirm external inbound reachability on the target port (e.g., `32400`, `25565`, `8123`) via `https://privatebyte.com/tools/port-checker/<PORT>`.

## Related Resources

- Sidecar Docker image & repo: [github.com/privatebyte-com/gateway](https://github.com/privatebyte-com/gateway)
- Client-side `wg0.conf` generator: [privatebyte.com/tools/wireguard-config-generator](https://privatebyte.com/tools/wireguard-config-generator)
- Dedicated `$3/mo` Static IPv4 Gateway: [privatebyte.com/gateway](https://privatebyte.com/gateway)
