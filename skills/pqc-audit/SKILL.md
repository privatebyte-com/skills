---
name: pqc-audit
description: Audit live Linux/macOS servers and remote hosts for post-quantum cryptography (PQC) and harvest-now, decrypt-later (HNDL) exposure across OpenSSH (mlkem768x25519-sha256 / sntrup761), TLS 1.3 (X25519MLKEM768), and WireGuard (256-bit PSK / Rosenpass), and apply safe remediation. Use when auditing server SSH/TLS/WireGuard post-quantum readiness or hardening key exchange. Do not use for auditing application source code libraries or replacing X.509 certificate signatures (ML-DSA).
---

# Post-Quantum Readiness Audit (`pqc-audit`)

Audit live Linux/macOS infrastructure for **harvest-now, decrypt-later (HNDL)** exposure across OpenSSH, TLS 1.3, and WireGuard using the bundled zero-dependency, read-only script at `scripts/pqc-audit.sh`.

## Workflow & Confirmation Gate

1. **Run read-only audit first** (never mutate `/etc/ssh`, `/etc/nginx`, or `/etc/wireguard` before inspecting results).
2. **Parse JSON output** (`--json`) and summarize PASS / WARN / FAIL per layer.
3. **STOP and ask for user confirmation** before writing any drop-in config or reloading `sshd`, `nginx`, or `wg0`.
4. **Re-run `scripts/pqc-audit.sh`** after remediation to verify exit code `0`.

---

## Step 1: Run the Bundled Audit Script

`scripts/pqc-audit.sh` is pure Bash 3.2+ with zero external dependencies and deterministic exit codes (`0` = pass, `1` = HNDL exposure found, `2` = usage error).

### Local Server Audit (use `sudo` to inspect `sshd -T` and `wg`)
```bash
sudo bash scripts/pqc-audit.sh --json
sudo bash scripts/pqc-audit.sh --print-fix
```

### Remote Host / Domain Audit
```bash
bash scripts/pqc-audit.sh --host example.com --json
bash scripts/pqc-audit.sh --host vps.example.com --ssh-port 2222 --tls-port 443 --print-fix
```

### Interpreting Edge Cases
- **Local OpenSSL < 3.5:** Probing remote TLS 1.3 hybrid PQ (`X25519MLKEM768`) requires **OpenSSL 3.5+** on the machine running the probe. If local OpenSSL is 3.0/3.2, `pqc-audit.sh` emits `WARN` (not a false `FAIL`). Verify by running `openssl list -kem-algorithms` or probing from an OpenSSL 3.5+ host.
- **WireGuard in remote mode:** Returns `SKIP` because WireGuard PSKs can only be inspected locally on the VPN node.
- **Scope boundary:** Audits **key exchange confidentiality** (the active HNDL threat), not PQ certificate signatures (`ML-DSA`).

---

## Step 2: Safe Remediation (Only After User Approval)

Always keep a second SSH session open and validate daemon syntax before reloading.

### 1. OpenSSH Hybrid PQ Key Exchange
Check supported algorithms on the target server first:
```bash
ssh -Q kex | grep -E 'mlkem|sntrup'
```
- **OpenSSH 9.9+** (supports `mlkem768x25519-sha256`):
  ```bash
  cat <<'EOF' > /etc/ssh/sshd_config.d/90-pqc-kex.conf
  KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512@openssh.com,curve25519-sha256,curve25519-sha256@libssh.org
  EOF
  sudo sshd -t && sudo systemctl reload ssh
  ```
- **OpenSSH 9.0–9.8** (omit `mlkem768x25519-sha256` or `sshd -t` will reject it):
  ```bash
  cat <<'EOF' > /etc/ssh/sshd_config.d/90-pqc-kex.conf
  KexAlgorithms sntrup761x25519-sha512@openssh.com,curve25519-sha256,curve25519-sha256@libssh.org
  EOF
  sudo sshd -t && sudo systemctl reload ssh
  ```

### 2. Nginx TLS 1.3 Hybrid PQ (`X25519MLKEM768`)
Verify Nginx is linked against OpenSSL 3.5+ (`nginx -V 2>&1 | grep -i openssl`), then configure:
```nginx
ssl_protocols TLSv1.3;
ssl_ecdh_curve X25519MLKEM768:X25519:secp256r1;
```
Validate with `sudo nginx -t && sudo systemctl reload nginx`.

### 3. WireGuard 256-Bit PresharedKey / Rosenpass
Generate one unique 256-bit PSK per peer pair (`wg genpsk`) and place `PresharedKey = <psk>` in `[Peer]` on **both** ends. Apply live without dropping active tunnels:
```bash
sudo wg syncconf wg0 <(sudo wg-quick strip wg0)
```
For automated ephemeral PQ PSK rotation, deploy `rosenpass`.

---

## Step 3: Post-Fix Verification

Re-run `scripts/pqc-audit.sh` and confirm:
- OpenSSH negotiates `mlkem768x25519-sha256` (or `sntrup761x25519-sha512`).
- TLS 1.3 negotiates `X25519MLKEM768`.
- WireGuard reports `0` peers with `(none)` PSK.

## Related Resources

- Upstream CLI repo: [github.com/privatebyte-com/pqc-audit](https://github.com/privatebyte-com/pqc-audit)
- Browser-native WireGuard PSK generator & PQC workbench: [privatebyte.com/post-quantum-checker](https://privatebyte.com/post-quantum-checker)
- OpenSSH & Nginx PQ migration guide: [privatebyte.com/blog/post-quantum-ssh-tls-vps-guide](https://privatebyte.com/blog/post-quantum-ssh-tls-vps-guide)
