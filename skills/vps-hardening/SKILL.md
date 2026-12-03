---
name: vps-hardening
description: Zero-lockout production security hardening for fresh Ubuntu and Debian Linux KVM VPS servers. Covers non-root sudo user setup, SSH key-only authentication with sshd -t validation, UFW firewall, fail2ban, unattended security updates, sysctl hardening, and swap/zram setup. Use when bootstrapping or securing a new Linux server.
---

# Zero-Lockout Linux VPS Hardening

Follow this sequence whenever bootstrapping or hardening a fresh Ubuntu or Debian VPS. Every step is ordered so you **never lock yourself out of SSH**.

## Non-Negotiable Safety Rules

1. **Always keep your current root SSH session open** until you have opened a *second* terminal and confirmed login as the new sudo user with SSH keys.
2. **Always run `sshd -t`** before reloading `ssh`/`sshd`.
3. **Always allow the SSH port in `ufw` BEFORE running `ufw enable`**.

---

## Step 1: System Updates & Baseline Packages

```bash
apt-get update && apt-get upgrade -y
apt-get install -y ufw fail2ban unattended-upgrades apt-listchanges curl ca-certificates jq
```

## Step 2: Create Non-Root Sudo User & Copy SSH Keys

```bash
NEW_USER="deploy"
adduser --disabled-password --gecos "" "$NEW_USER"
usermod -aG sudo "$NEW_USER"

mkdir -p "/home/$NEW_USER/.ssh"
cp /root/.ssh/authorized_keys "/home/$NEW_USER/.ssh/authorized_keys"
chown -R "$NEW_USER:$NEW_USER" "/home/$NEW_USER/.ssh"
chmod 700 "/home/$NEW_USER/.ssh"
chmod 600 "/home/$NEW_USER/.ssh/authorized_keys"
```

Test in a **separate terminal** right now:
```bash
ssh deploy@SERVER_IP "sudo id"
```
Do **not** proceed to Step 3 until this succeeds.

---

## Step 3: Harden OpenSSH via Drop-In Config

Prefer `/etc/ssh/sshd_config.d/99-hardening.conf` instead of editing `/etc/ssh/sshd_config` directly (survives distro package upgrades):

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

Verify in a **new terminal** that key login as `deploy` still works and password/root login is rejected.

---

## Step 4: Firewall (`ufw`)

Allow SSH (and web ports if needed) **before** enabling:

```bash
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
# Uncomment if hosting web services:
# ufw allow 80/tcp
# ufw allow 443/tcp
ufw --force enable
ufw status verbose
```

---

## Step 5: Fail2ban & Unattended Security Upgrades

Configure `fail2ban` with a clean `jail.local` (using `systemd` backend for modern Ubuntu/Debian):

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
fail2ban-client status sshd
```

Enable automatic security patches:
```bash
dpkg-reconfigure -f noninteractive unattended-upgrades
```

---

## Step 6: Kernel Network Hardening (`sysctl`)

```bash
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

---

## Step 7: Optional Post-Hardening Checks

- **Post-quantum SSH/TLS/WireGuard check:** Pair with the `pqc-audit` skill or run `pqc-audit.sh --print-fix`.
- **Swap safety net (for 1–4 GB RAM VPS):** Add a 2 GB swapfile with `vm.swappiness=10` if OOM kills are a risk.
- **External port verification:** Confirm only intended ports are reachable from outside using [privatebyte.com/tools/port-checker](https://privatebyte.com/tools/port-checker).
