#!/usr/bin/env bash
# SoMaro OS 1.00.1 Early Access - live image customization (runs inside chroot after pacstrap)
set -euo pipefail

LIVE_HASH='$6$somaro123$fAkD5sxaqbcevo/cGK/aF2eht0TM1dx0RBhcjBQhVbXoI7tK0yQLxOsYtYGOuRFExDrzLEN1dKZsuPqs2zBE/.'

# --- 1. Live user: safety net in case pacstrap reset passwd/shadow
if ! id somaro >/dev/null 2>&1; then
    echo 'somaro:x:1000:1000:SoMaro Live:/home/somaro:/usr/bin/zsh' >> /etc/passwd
fi
if ! grep -q '^somaro:' /etc/shadow; then
    echo "somaro:${LIVE_HASH}:20000:0:99999:7:::" >> /etc/shadow
fi
getent group wheel >/dev/null || groupadd -r wheel
usermod -aG wheel,video,audio,storage,network,input,render,optical,power,rfkill somaro
install -d -o 1000 -g 1000 -m 0750 /home/somaro
cp -dRT --update=none --preserve=mode,timestamps,links /etc/skel/. /home/somaro/
chown -hR 1000:1000 /home/somaro
chmod 400 /etc/shadow /etc/gshadow 2>/dev/null || true

# --- 2. Locales (English UI + Persian)
locale-gen

# --- 3. Executable bits for SoMaro tools
chmod 0755 /usr/local/bin/somaro-* 2>/dev/null || true
chmod 0644 /usr/local/bin/somaro-lib.sh 2>/dev/null || true

# --- 4. Services
systemctl enable NetworkManager.service bluetooth.service >/dev/null 2>&1 || true
ln -sf /usr/lib/systemd/system/sddm.service /etc/systemd/system/display-manager.service

# --- 5. Plymouth theme + font cache
test -f /usr/share/plymouth/themes/somaro/somaro.plymouth && plymouth-set-default-theme somaro >/dev/null 2>&1 || true
fc-cache -f >/dev/null 2>&1 || true

# --- 6. Live-only note for the welcome app
touch /etc/somaro-live

exit 0
