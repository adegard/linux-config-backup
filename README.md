# Linux Config Backup

Lightweight backup of Linux configurations for reinstall survival. Backs up only **configs and dotfiles** — no data, no apps, no bloat.

## What's backed up

| Category | Contents |
|----------|----------|
| Dotfiles | `.bashrc`, `.profile`, `.bash_aliases`, `.gitconfig`, `.vimrc` |
| App configs | Entire `~/.config/` directory |
| Desktop entries | `~/.local/share/applications/` |
| System configs | `/etc/sysctl.d/`, `/etc/default/grub`, `/etc/fstab` |
| Crontab | User cron jobs |
| Package list | All manually installed apt packages |

Typical backup size: **5-20 MB**.

## Usage

### Backup

```bash
chmod +x backup-configs.sh
./backup-configs.sh
```

Creates `~/backup-configs-YYYYMMDD.tar.gz`.

### Restore (after fresh install)

```bash
chmod +x restore.sh
./restore.sh ~/backup-configs-YYYYMMDD.tar.gz
```

### Manual restore

```bash
tar xzf backup-configs-YYYYMMDD.tar.gz
cd backup-configs-YYYYMMDD

# Dotfiles
cp .bashrc .profile ~/

# App configs
cp -r config/* ~/.config/

# System configs
sudo cp *.conf /etc/sysctl.d/
sudo cp grub /etc/default/grub
sudo sysctl --system

# Reinstall packages
sudo xargs apt install -y < manual-packages.txt

# Crontab
crontab crontab-backup.txt
```

## Why not use something bigger?

| Tool | Backup size | What it does |
|------|------------|--------------|
| **This script** | 5-20 MB | Configs only — exactly what you need for a reinstall |
| Timeshift | GB | Full system snapshot — overkill for reinstall |
| rsync full | GB | Everything including data and apps |

## Requirements

- bash
- tar
- Standard Linux utilities

No dependencies. No install required. Just copy the scripts and run.

---

For an overview of all my other projects, see https://adegard.github.io/blog/
