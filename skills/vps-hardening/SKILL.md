---
name: vps-hardening
description: Zero-lockout production security hardening for Ubuntu and Debian KVM VPS servers, with a read-only posture audit script and explicit fixes for Ubuntu 24.04 ssh.socket and Docker bypassing UFW. Use when bootstrapping or securing a Linux VPS. Do not use for Kubernetes nodes, RHEL/SELinux enterprise compliance, or application-level code security audits.
---

# Zero-Lockout Linux VPS Hardening

Bootstrap and harden Ubuntu/Debian KVM VPS servers without SSH lockouts or silent Docker firewall bypasses.

## Non-Negotiable Safety Gates

1. **Audit first:** Run `sudo bash scripts/hardening-audit.sh` and show the user current gaps before modifying anything.
2. **Keep root SSH open** until a **second terminal** confirms `ssh <user>@<IP> "sudo id"` succeeds with SSH keys.
3. **Always run `sshd -t`** before reloading SSH, and **allow the SSH port in `ufw` BEFORE `ufw enable`**.
4. **STOP for user confirmation** before disabling `PermitRootLogin` or enabling `ufw`.

---

## Step 1: Audit Current Posture

```bash
sudo bash scripts/hardening-audit.sh
```

## Step 2: Baseline Packages & Non-Root Sudo User

```bash
apt-get update && apt-get upgrade -y
apt-get install -y ufw fail2ban unattended-upgrades apt-listchanges curl ca-certificates jq

NEW_USER="deploy"
adduser --disabled-password --gecos "" "$NEW_USER"
usermod -aG sudo "$NEW_USER"
install -d -m 700 -o "$NEW_USER" -g "$NEW_USER" "/home/$NEW_USER/.ssh"
install -m 600 -o "$NEW_USER" -g "$NEW_USER" /root/.ssh/authorized_keys "/home/$NEW_USER/.ssh/authorized_keys"
```

Verify in a **new terminal** (`ssh deploy@SERVER_IP "sudo id"`) before continuing.

---

## Step 3: OpenSSH Drop-In & Ubuntu 24.04 `ssh.socket` Footgun

Write `/etc/ssh/sshd_config.d/99-hardening.conf` (survives distro upgrades):
```bash
cat <<'EOF' > /etc/ssh/sshd_config.d/99-hardening.conf
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
PermitEmptyPasswords no
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
EOF
sshd -t && systemctl reload ssh
```

> **Ubuntu 24.04+ Footgun (`ssh.socket`):** On Ubuntu 24.04+, `ssh.socket` controls the listening port. Changing `Port` inside `sshd_config` is **silently ignored** unless you either override `ssh.socket` (`systemctl edit ssh.socket` with `ListenStream=` then `ListenStream=2222`, followed by `systemctl daemon-reload && systemctl restart ssh.socket`) or switch back to `ssh.service`. Always check `scripts/hardening-audit.sh` output first.

---

## Step 4: UFW + Docker Bypass Prevention

```bash
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
# ufw allow 80/tcp && ufw allow 443/tcp
ufw --force enable
```

> **Docker + UFW Footgun:** Docker writes directly to `iptables` `PREROUTING`/`DOCKER` chains, **completely bypassing UFW** for any container published with `-p 5432:5432` (which binds `0.0.0.0:5432`).
> - **Best fix:** Always bind internal services to loopback (`-p 127.0.0.1:5432:5432`) and only expose public ports via Nginx/Caddy.
> - **Alternative:** Enforce rules in the `DOCKER-USER` iptables chain rather than relying on UFW alone.

---

## Step 5: Fail2ban, Unattended Upgrades & Kernel `sysctl`

```bash
cat <<'EOF' > /etc/fail2ban/jail.local
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5
backend = systemd

[sshd]
enabled = true
EOF
systemctl enable --now fail2ban
dpkg-reconfigure -f noninteractive unattended-upgrades

cat <<'EOF' > /etc/sysctl.d/99-hardening.conf
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv4.icmp_echo_ignore_broadcasts = 1
EOF
sysctl --system
```

## Step 6: Post-Hardening Verification

1. Re-run `sudo bash scripts/hardening-audit.sh`.
2. Pair with `pqc-audit` to harden OpenSSH/TLS/WireGuard against harvest-now, decrypt-later attacks.
3. Verify external port exposure from outside at [privatebyte.com/tools/port-checker](https://privatebyte.com/tools/port-checker).
