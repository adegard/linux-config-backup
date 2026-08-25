#!/bin/bash
# Lightweight Linux config backup for reinstall survival
# Backs up only configs, dotfiles, and package lists — no data, no apps

set -e

DATE=$(date +%Y%m%d)
BACKUP_NAME="backup-configs-$DATE"
BACKUP_DIR="/tmp/$BACKUP_NAME"

echo "=== Linux Config Backup ==="
echo "Creating backup in $BACKUP_DIR ..."
mkdir -p "$BACKUP_DIR"

# --- Dotfiles ---
echo "[1/5] Backing up dotfiles..."
for f in ~/.bashrc ~/.profile ~/.bash_aliases ~/.gitconfig ~/.vimrc; do
    [ -f "$f" ] && cp "$f" "$BACKUP_DIR/"
done

# --- App configs ---
echo "[2/5] Backing up ~/.config ..."
cp -rL ~/.config "$BACKUP_DIR/config" 2>/dev/null || true

# --- Desktop entries ---
echo "[3/5] Backing up desktop entries..."
cp -r ~/.local/share/applications "$BACKUP_DIR/local-share-apps" 2>/dev/null || true

# --- System configs ---
echo "[4/5] Backing up system configs..."
sudo cp /etc/sysctl.d/*.conf "$BACKUP_DIR/" 2>/dev/null || true
sudo cp /etc/default/grub "$BACKUP_DIR/" 2>/dev/null || true
sudo cp /etc/fstab "$BACKUP_DIR/" 2>/dev/null || true

# --- Crontab ---
crontab -l > "$BACKUP_DIR/crontab-backup.txt" 2>/dev/null || true

# --- Installed packages list ---
echo "[5/5] Generating package list..."
apt-mark showmanual | sort > "$BACKUP_DIR/manual-packages.txt"

# --- Create tarball ---
cd /tmp
tar czf "$HOME/$BACKUP_NAME.tar.gz" "$BACKUP_NAME"
rm -rf "$BACKUP_DIR"

SIZE=$(du -sh "$HOME/$BACKUP_NAME.tar.gz" | cut -f1)
echo ""
echo "=== Done! ==="
echo "Backup saved: ~/$BACKUP_NAME.tar.gz ($SIZE)"
echo ""
echo "To restore:"
echo "  tar xzf $BACKUP_NAME.tar.gz"
echo "  cd $BACKUP_NAME"
echo "  cp .bashrc .profile ~/"
echo "  cp -r config/* ~/.config/"
echo "  sudo cp *.conf /etc/sysctl.d/"
echo "  sudo cp grub /etc/default/grub"
echo "  sudo xargs apt install -y < manual-packages.txt"
