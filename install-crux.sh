#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ROOTFS_URL="${1:-https://git.crux.nu/system/crux-rootfs/releases/download/3.8/crux-3.8-arm64.rootfs.tar.xz}"
CRUX_DIR="$HOME/crux-rootfs"
BIN_LAUNCHER="$PREFIX/bin/start-crux"
ARCHIVE_PATH="$HOME/crux-rootfs.tar.xz"

echo "[1/5] Uninstalling previous CRUX installation (if present)..."
if [ -e "$CRUX_DIR" ]; then
  chmod -R u+w "$CRUX_DIR" 2>/dev/null || true
  rm -rf "$CRUX_DIR"
fi
rm -f "$BIN_LAUNCHER" "$ARCHIVE_PATH"

echo "[2/5] Updating Termux packages and installing dependencies..."
pkg update -y && pkg install -y proot tar xz-utils curl

echo "[3/5] Downloading CRUX rootfs..."
curl -L --fail -o "$ARCHIVE_PATH" "$ROOTFS_URL"

echo "[4/5] Extracting fresh rootfs into $CRUX_DIR..."
mkdir -p "$CRUX_DIR"
proot --link2symlink tar -xJf "$ARCHIVE_PATH" -C "$CRUX_DIR" --exclude='dev/*'

if [ ! -s "$CRUX_DIR/etc/resolv.conf" ]; then
  mkdir -p "$CRUX_DIR/etc"
  printf "nameserver 8.8.8.8\n" > "$CRUX_DIR/etc/resolv.conf"
fi

echo "[5/5] Creating launcher at $BIN_LAUNCHER..."
cat <<'EOF' > "$BIN_LAUNCHER"
#!/data/data/com.termux/files/usr/bin/bash
unset LD_PRELOAD

CRUX_SHELL="/bin/bash"
if [ ! -x "$HOME/crux-rootfs/bin/bash" ]; then
  CRUX_SHELL="/bin/sh"
fi

exec proot \
  --link2symlink \
  -0 \
  -r "$HOME/crux-rootfs" \
  -b /dev \
  -b /proc \
  -b /sys \
  -b /sdcard \
  -w /root \
  /usr/bin/env -i \
  HOME=/root \
  TERM="$TERM" \
  PS1='\[\e[32m\]$([ "$EUID" -eq 0 ] && echo "crux" || echo "\u"):-$\[\e[0m\] ' \
  PATH=/bin:/usr/bin:/sbin:/usr/sbin \
  "$CRUX_SHELL" -l
EOF

chmod +x "$BIN_LAUNCHER"
rm -f "$ARCHIVE_PATH"

echo "Done. Run 'start-crux' to enter fresh CRUX."
