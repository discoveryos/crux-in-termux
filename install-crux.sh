#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOTFS_URL="${1:-https://crux.nu}"
CRUX_USER="${2:-user}"
CRUX_DIR="$HOME/crux-rootfs"
BIN_LAUNCHER="$PREFIX/bin/start-crux"
ARCHIVE_PATH="$HOME/crux-rootfs.tar.xz"

echo "[1/6] Uninstalling previous CRUX installation (if present)..."
if [ -e "$CRUX_DIR" ]; then
  chmod -R u+w "$CRUX_DIR" 2>/dev/null || true
  rm -rf "$CRUX_DIR"
fi
rm -f "$BIN_LAUNCHER" "$ARCHIVE_PATH"

echo "[2/6] Updating Termux packages and installing dependencies..."
pkg update -y && pkg install -y proot tar xz-utils curl

echo "[3/6] Downloading CRUX rootfs..."
curl -L --fail -o "$ARCHIVE_PATH" "$ROOTFS_URL"

echo "[4/6] Extracting fresh rootfs into $CRUX_DIR..."
mkdir -p "$CRUX_DIR"
proot --link2symlink tar -xJf "$ARCHIVE_PATH" -C "$CRUX_DIR" --exclude='dev/*'

if [ ! -s "$CRUX_DIR/etc/resolv.conf" ]; then
  mkdir -p "$CRUX_DIR/etc"
  printf "nameserver 8.8.8.8\n" > "$CRUX_DIR/etc/resolv.conf"
fi

echo "[5/6] Configuring user '$CRUX_USER', sudo, and green shell prompt..."
# Persist green prompt in /etc/profile so login shells (su -) keep it
cat <<'EOF' >> "$CRUX_DIR/etc/profile"

if [ -n "$BASH_VERSION" ]; then
  export PS1='\[\e[32m\]$([ "$EUID" -eq 0 ] && echo "crux" || echo "\u"):-$\[\e[0m\] '
else
  export PS1='$([ "$(id -u)" -eq 0 ] && echo "crux:-# " || echo "${USER:-user}:-$ ")'
fi
EOF

# Create normal user and configure sudo inside proot
proot --link2symlink -0 -r "$CRUX_DIR" -b /dev -b /proc -b /sys /bin/sh -c "
  groupadd -f wheel
  id -u '$CRUX_USER' >/dev/null 2>&1 || useradd -m -G wheel -s /bin/bash '$CRUX_USER'
  passwd -d '$CRUX_USER' >/dev/null 2>&1 || true
  if [ -d /etc/sudoers.d ]; then
    echo '$CRUX_USER ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/'$CRUX_USER'
    chmod 0440 /etc/sudoers.d/'$CRUX_USER'
  elif [ -f /etc/sudoers ]; then
    echo '$CRUX_USER ALL=(ALL:ALL) NOPASSWD: ALL' >> /etc/sudoers
  fi
"

echo "[6/6] Creating launcher at $BIN_LAUNCHER..."
cat <<EOF > "$BIN_LAUNCHER"
#!/data/data/com.termux/files/usr/bin/bash
unset LD_PRELOAD

CRUX_SHELL="/bin/bash"
if [ ! -x "$CRUX_DIR/bin/bash" ]; then
  CRUX_SHELL="/bin/sh"
fi

# Run 'start-crux' for root, or 'start-crux <username>' for a normal user
TARGET_USER="\${1:-root}"

if [ "\$TARGET_USER" = "root" ]; then
  USER_FLAG="-0"
  TARGET_HOME="/root"
else
  USER_FLAG="-i \$TARGET_USER"
  TARGET_HOME="/home/\$TARGET_USER"
fi

exec proot \\
  --link2symlink \\
  \$USER_FLAG \\
  -r "$CRUX_DIR" \\
  -b /dev \\
  -b /proc \\
  -b /sys \\
  -b /sdcard \\
  -w "\$TARGET_HOME" \\
  /usr/bin/env -i \\
  HOME="\$TARGET_HOME" \\
  USER="\$TARGET_USER" \\
  TERM="\$TERM" \\
  PATH=/bin:/usr/bin:/sbin:/usr/sbin \\
  "\$CRUX_SHELL" -l
EOF

chmod +x "$BIN_LAUNCHER"
rm -f "$ARCHIVE_PATH"

echo "Done!"
echo "  Root shell:  start-crux"
echo "  User shell:  start-crux $CRUX_USER"
