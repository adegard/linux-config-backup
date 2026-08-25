#!/bin/bash
# Restore script — run after a fresh Linux install
# Usage: ./restore.sh backup-configs-YYYYMMDD.tar.gz

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <backup-archive.tar.gz>"
    exit 1
fi

ARCHIVE="$1"
EXTRACT_DIR="/tmp/restore-$$"

echo "=== Linux Config Restore ==="
echo "Extracting $ARCHIVE ..."
mkdir -p "$EXTRACT_DIR"
tar xzf "$ARCHIVE" -C "$EXTRACT_DIR"

# Find the backup folder inside
BACKUP_DIR=$(find "$EXTRACT_DIR" -maxdepth 1 -type d -name "backup-configs-*" | head -1)

if [ -z "$BACKUP_DIR" ]; then
    echo "Error: invalid backup archive"
    rm -rf "$EXTRACT_DIR"
    exit 1
fi

# --- Restore dotfiles ---
echo "[1/4] Restoring dotfiles..."
for f in .bashrc .profile .bash_aliases .gitconfig .vimrc; do
    [ -f "$BACKUP_DIR/$f" ] && cp "$BACKUP_DIR/$f" ~/
done

# --- Restore app configs ---
echo "[2/4] Restoring ~/.config ..."
[ -d "$BACKUP_DIR/config" ] && cp -r "$BACKUP_DIR/config/"* ~/.config/

# --- Restore system configs ---
echo "[3/4] Restoring system configs..."
[ -f "$BACKUP_DIR/grub" ] && sudo cp "$BACKUP_DIR/grub" /etc/default/grub
for f in "$BACKUP_DIR"/*.conf; do
    [ -f "$f" ] && sudo cp "$f" /etc/sysctl.d/
done
sudo sysctl --system 2>/dev/null || true

# --- Install packages ---
echo "[4/4] Installing packages..."
if [ -f "$BACKUP_DIR/manual-packages.txt" ]; then
    sudo xargs apt install -y < "$BACKUP_DIR/manual-packages.txt"
fi

# --- Restore crontab ---
[ -f "$BACKUP_DIR/crontab-backup.txt" ] && crontab "$BACKUP_DIR/crontab-backup.txt"

# Cleanup
rm -rf "$EXTRACT_DIR"

echo ""
echo "=== Restore complete! ==="
echo "Log out and back in for all changes to take effect."
