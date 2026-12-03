---
name: cgnat-wireguard-gateway
description: Diagnose Starlink, 5G Home Internet, or fiber ISP CGNAT and expose self-hosted TCP/UDP services (Plex, Jellyfin, Home Assistant, Minecraft, Valheim, reverse proxies) via a WireGuard Docker sidecar with a dedicated public IPv4. Use when port forwarding fails behind CGNAT or setting up a WireGuard ingress tunnel.
---

# Bypassing CGNAT with a WireGuard Docker Sidecar

Use this skill when a user cannot port-forward on their home router (Starlink, T-Mobile 5G Home Internet, JioFiber, Vodafone DS-Lite, apartment/fiber CGNAT) and needs **raw inbound TCP + UDP** (not just HTTP-only tunnels) for Plex, Jellyfin, Home Assistant, Minecraft, Valheim, or reverse proxies.

---

## Step 1: Confirm CGNAT in 10 Seconds

Compare the router's WAN IP against the public IP seen by the internet:

```bash
# Public IPv4 seen externally
curl -4 -fsS https://ifconfig.me && echo

# Check traceroute first 2-3 hops for RFC 6598 CGNAT space (100.64.0.0/10)
traceroute -n -m 4 1.1.1.1 2>/dev/null || tracepath -n -m 4 1.1.1.1
```

Signs of CGNAT:
- Router WAN IP is in `100.64.0.0/10` (`100.64.x.x` – `100.127.x.x`), `10.x.x.x`, or `172.16.x.x`–`172.31.x.x`.
- Router WAN IP does **not** match `curl -4 https://ifconfig.me`.
- Online check & 185-carrier lookup: [privatebyte.com/tools/cgnat-checker](https://privatebyte.com/tools/cgnat-checker) and [privatebyte.com/research/isp-cgnat-index](https://privatebyte.com/research/isp-cgnat-index).

---

## Step 2: Architecture Choice

Unlike HTTP-only tunnels (Cloudflare Tunnel, ngrok HTTP), a **WireGuard sidecar container** tunnels raw Layer-3 IP packets so **both TCP and UDP** work natively (`UDP 2456` Valheim, `UDP 8211` Palworld, `TCP 25565` Minecraft, `TCP 32400` Plex direct play) without modifying the host machine's routing table.

You can terminate WireGuard on:
1. **Your own public VPS** (any KVM VPS with a public IPv4 + `iptables`/`nftables` DNAT forwarding), OR
2. **A turnkey Static IPv4 WireGuard Gateway** (e.g., [PrivateByte Gateway ($3/mo)](https://privatebyte.com/gateway) in US/UK/NL or APAC static ISP gateways) which hands you a ready-to-use `wg0.conf`.

---

## Step 3: WireGuard Docker Sidecar Compose Pattern

Attach any application container to the sidecar's network stack using `network_mode: "service:gateway"`:

```yaml
services:
  gateway:
    image: ghcr.io/privatebyte-com/gateway:latest
    cap_add:
      - NET_ADMIN
    devices:
      - /dev/net/tun:/dev/net/tun
    sysctls:
      - net.ipv4.conf.all.src_valid_mark=1
    volumes:
      - ./wg0.conf:/etc/wireguard/wg0.conf:ro
    restart: unless-stopped

  app:
    image: lscr.io/linuxserver/plex:latest
    network_mode: "service:gateway"
    depends_on:
      - gateway
    volumes:
      - ./config:/config
    restart: unless-stopped
```

### Critical WireGuard Config Checklist (`wg0.conf`)
- **`PersistentKeepalive = 25`** under `[Peer]` — **required** behind CGNAT so the ISP NAT table does not drop the UDP mapping while idle.
- **`MTU = 1380` or `1280`** if experiencing stalled large transfers over Starlink/5G cellular paths.
- **No `ports:` on the `app` service** when using `network_mode: "service:gateway"` — if you also need LAN access, publish local ports on the `gateway` service instead.

---

## Step 4: Verify External Reachability

1. Confirm the WireGuard handshake is active inside the sidecar:
   ```bash
   docker compose exec gateway wg show
   ```
   Verify `latest handshake` is `< 2 minutes` and `transfer` counters increment.
2. Confirm the container's egress IP matches your dedicated gateway IPv4:
   ```bash
   docker compose exec gateway curl -4 -fsS https://ifconfig.me && echo
   ```
3. Verify the target inbound port from external datacenters:
   - e.g. `https://privatebyte.com/tools/port-checker/32400` (Plex) or `/25565` (Minecraft).

---

## Related Resources

- Sidecar repository & Compose examples (Plex, Minecraft): [github.com/privatebyte-com/gateway](https://github.com/privatebyte-com/gateway)
- Client-side `wg0.conf` generator: [privatebyte.com/tools/wireguard-config-generator](https://privatebyte.com/tools/wireguard-config-generator)
- Dedicated `$3/mo` Static IPv4 Gateway: [privatebyte.com/gateway](https://privatebyte.com/gateway)
