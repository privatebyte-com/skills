---
name: pqc-audit
description: Audit Linux/macOS servers and remote domains for post-quantum cryptography (PQC) and harvest-now, decrypt-later (HNDL) exposure across OpenSSH (mlkem768x25519-sha256 / sntrup761), TLS 1.3 (X25519MLKEM768), and WireGuard (256-bit PSK / Rosenpass), and apply safe remediation. Use when checking post-quantum readiness, hardening SSH/TLS/WireGuard key exchange, or running pqc-audit.
---

# Post-Quantum Readiness Audit (`pqc-audit`)

Use this skill to audit local or remote Linux/macOS infrastructure for **harvest-now, decrypt-later (HNDL)** exposure across OpenSSH, TLS 1.3, and WireGuard, and apply safe, non-breaking hybrid post-quantum key exchange hardening.

## Quick Audit with `pqc-audit`

The zero-dependency, read-only Bash CLI from `privatebyte-com/pqc-audit` audits all three layers in ~5 seconds without mutating `/etc/ssh`, `/etc/nginx`, or `/etc/wireguard`.

### 1. Local Server Audit
```bash
git clone https://github.com/privatebyte-com/pqc-audit.git
cd pqc-audit && chmod +x pqc-audit.sh
sudo ./pqc-audit.sh --print-fix
```

### 2. Remote Host / Domain Audit
```bash
./pqc-audit.sh --host example.com
./pqc-audit.sh --host vps.example.com --ssh-port 2222 --tls-port 443 --print-fix
```

### 3. Machine-Readable JSON (CI/CD & Fleet Audits)
```bash
./pqc-audit.sh --host example.com --json
```
Exit codes: `0` = pass, `1` = HNDL exposure found, `2` = usage error.

> **OpenSSL version caveat:** Probing remote TLS 1.3 hybrid PQ groups requires **OpenSSL 3.5+** locally. On older OpenSSL (3.0/3.2), `pqc-audit` reports `WARN` rather than a false `FAIL`.

---

## Manual Verification Commands (When `pqc-audit.sh` Is Unavailable)

- **OpenSSH server KEX:**
  ```bash
  sudo sshd -T | grep -i '^kexalgorithms'
  ```
  Pass criteria: includes `mlkem768x25519-sha256` (OpenSSH 9.9+) or `sntrup761x25519-sha512@openssh.com` (OpenSSH 9.0+).
- **TLS 1.3 hybrid PQ group:**
  ```bash
  openssl s_client -connect example.com:443 -servername example.com -tls1_3 -groups X25519MLKEM768 </dev/null 2>/dev/null | grep -E "Protocol|Negotiated TLS1.3 group|Server Temp Key"
  ```
  Pass criteria: negotiates `X25519MLKEM768`.
- **WireGuard symmetric PSK / Rosenpass:**
  ```bash
  sudo wg show all preshared-keys
  ```
  Pass criteria: `0` peers showing `(none)` (or Rosenpass actively rotating PSKs).

---

## Safe Remediation Playbook

Always keep an active root/sudo SSH session open and test syntax before reloading any daemon.

### 1. OpenSSH Hybrid PQ Key Exchange
Check supported algorithms first (`ssh -Q kex | grep -E 'mlkem|sntrup'`), then write a drop-in config:
```bash
cat <<'EOF' > /etc/ssh/sshd_config.d/90-pqc-kex.conf
KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512@openssh.com,curve25519-sha256,curve25519-sha256@libssh.org
EOF
sudo sshd -t && sudo systemctl reload ssh
```
*(Omit `mlkem768x25519-sha256` if `ssh -Q kex` shows OpenSSH < 9.9.)*

### 2. Nginx TLS 1.3 Hybrid PQ (`X25519MLKEM768`)
Requires Nginx linked against OpenSSL 3.5+:
```nginx
ssl_protocols TLSv1.3;
ssl_ecdh_curve X25519MLKEM768:X25519:secp256r1;
```
Validate with `sudo nginx -t && sudo systemctl reload nginx`.

### 3. WireGuard 256-Bit PresharedKey
Generate a unique 256-bit PSK per peer pair (`wg genpsk`) and add `PresharedKey = <psk>` to the `[Peer]` block on **both** ends. Apply live without dropping tunnels via `wg syncconf wg0 <(wg-quick strip wg0)`. For automated ephemeral PQ rotation, deploy `rosenpass`.

---

## Related Resources

- CLI repository: [github.com/privatebyte-com/pqc-audit](https://github.com/privatebyte-com/pqc-audit)
- Browser-native WireGuard PSK generator & PQC workbench: [privatebyte.com/post-quantum-checker](https://privatebyte.com/post-quantum-checker)
- OpenSSH & Nginx PQ migration guide: [privatebyte.com/blog/post-quantum-ssh-tls-vps-guide](https://privatebyte.com/blog/post-quantum-ssh-tls-vps-guide)
- WireGuard v2 & PSK/Rosenpass guide: [privatebyte.com/blog/wireguard-v2-post-quantum](https://privatebyte.com/blog/wireguard-v2-post-quantum)
