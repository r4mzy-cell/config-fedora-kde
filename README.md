# KDE Plasma Configuration Backup (Fedora)

Complete backup of KDE Plasma 6 configuration for Fedora Linux, including panel layout, widgets, KWin effects, shortcuts, themes, and systemd services.

## 📁 Structure

```
kde-backup/
├── config/                    # ~/.config KDE settings
│   ├── kdeglobals             # Global KDE settings (colors, fonts, icons)
│   ├── kglobalshortcutsrc     # Global keyboard shortcuts
│   ├── kwinrc                 # KWin window manager config (effects, tiling)
│   ├── kwinoutputconfig.json  # Display/output configuration
│   ├── kwinrulesrc            # Window rules
│   ├── kscreenlockerrc        # Lock screen settings
│   ├── plasma-org.kde.plasma.desktop-appletsrc  # Panel layout & widgets
│   ├── plasma-workspace/env/  # Plasma environment scripts
│   ├── autostart/             # Autostart applications
│   ├── gtk-3.0/ & gtk-4.0/    # GTK theming (Breeze + Win11 icons)
│   ├── qt6ct/                 # Qt6 configuration
│   ├── fastfetch/             # Fastfetch config + custom logo (combined-logo.png)
│   └── plymouth/              # Plymouth boot theme (system-wide)
│       ├── plymouthd.conf
│       └── themes/huntShowdown-plymouth/
│
├── local-share/               # ~/.local/share Plasma data
│   ├── plasma/plasmoids/      # Custom plasmoids (6):
│   │   ├── Modern Clock (com.github.prayag2.modernclock)
│   │   ├── KDE Control Station (KdeControlStation)
│   │   ├── Andromeda Launcher (AndromedaLauncher)
│   │   ├── Panel Colorizer (luisbocanegra.panel.colorizer)
│   │   ├── Command Output (com.github.zren.commandoutput)
│   │   └── Audio Visualizer (luisbocanegra.audio.visualizer)
│   ├── plasma/wallpapers/     # Video wallpaper (Smart Video Wallpaper Reborn)
│   ├── color-schemes/         # Custom color schemes (Sweet, Ant-Dark, etc.)
│   ├── konsole/               # Konsole profiles & color schemes
│   ├── plasma-systemmonitor/  # System Monitor layouts
│   ├── wallpaper-selector/    # Custom wallpaper selector with Qt overlay
│   └── splash/                # Splash themes (fork-fastfetch-splash)
│
├── systemd/                   # systemd user services
│   ├── enabled-services.txt   # List of enabled user services
│   ├── active-services.txt    # Currently active services
│   ├── timers.txt             # User timers
│   └── user-overrides/        # Custom service drop-ins
│
├── shell/                     # Shell configuration
│   ├── .bashrc                # Bash config with fastfetch
│   ├── .bash_profile
│   └── .bash_logout
│
└── metadata/                  # Backup metadata
    ├── backup-info.txt        # System info, package lists
    ├── kde-packages.txt       # Installed KDE RPM packages
    └── flatpak-apps.txt       # Installed Flatpak apps
```

## 🎨 Current Setup Highlights

| Component | Configuration |
|-----------|---------------|
| **Panels** | **Top (Primary)**: Kickoff, Panel Colorizer (Transparent), Spacers, Digital Clock, Battery, System Tray<br>**Bottom (Dock)**: Panel Colorizer, Icons-Only Task Manager (5 launchers) |
| **Desktop** | Folder view with video wallpaper (silver-dragon.3840x2160.mp4, multiple videos in /run/media/r4mzy/linux/wallpaper/) |
| **KWin Effects** | Cube, Magic Lamp, Wobbly Windows, Translucency, Overview, Grid View |
| **Shortcuts** | Meta+W (Overview), Meta+G (Grid), Meta+D (Desktop), Meta+T (Tiling), Meta+C (Cube), Meta+M (Wallpaper Selector) |
| **Tiling** | 3-zone layout (25%-50%-25%) on all 4 virtual desktops |
| **Theme** | Sweet-Mars look-and-feel, Win11-black-dark icons, Breeze GTK |
| **Color Scheme** | Sweet-Mars (dark, blue accent) |
| **Lockscreen** | Custom wallpaper (lockscreen-r1999-frame.jpg) |
| **Splash Screen** | fork-fastfetch-splash (DeadIndian fork) |
| **Boot Screen** | Plymouth: huntShowdown-plymouth (173 frames) |
| **Fastfetch** | Custom logo (combined-logo.png), kitty protocol, 28-char width |

## 📦 Custom Plasmoids Included

| Plasmoid | Source | Description |
|----------|--------|-------------|
| Modern Clock | [prayag2/kde_modernclock](https://github.com/prayag2/kde_modernclock) | Clean date/time display |
| KDE Control Station | [EliverLara/kde-control-station](https://github.com/EliverLara/kde-control-station) | Quick settings panel |
| Andromeda Launcher | [EliverLara/AndromedaLauncher](https://github.com/EliverLara/AndromedaLauncher) | Modern application launcher |
| Panel Colorizer | [luisbocanegra/plasma-panel-colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer) | Dynamic panel theming |
| Command Output | [zren/plasma-commandoutput](https://github.com/zren/plasma-commandoutput) | Run commands, show output on panel |
| Audio Visualizer | [luisbocanegra/audio-visualizer](https://github.com/luisbocanegra/audio-visualizer) | Audio spectrum/visualizer widget |
| Smart Video Wallpaper | [luisbocanegra/smart-video-wallpaper](https://github.com/luisbocanegra/smart-video-wallpaper) | Video wallpaper with day/night cycle |

## 🔧 Usage

### Backup Current Config (KDE User Config)
```bash
./backup-kde.sh
```

### Backup System Power Config (NEW - System Level)
```bash
./backup-power-config.sh
```
Backs up GRUB params, thermald, tuned, modprobe.d, Plymouth theme, and creates disable-turbo systemd service to `/run/media/r4mzy/linux/my-config-backup/power/` (ext4 partition, nvme0n1p9)

### Restore Config (KDE User Config)
```bash
# Interactive restore (prompts for confirmation)
./restore-kde.sh

# Or restore from specific backup timestamp
./restore-kde.sh 2026-12-14_15-08-45
```

### Restore System Power Config (NEW - System Level, requires sudo)
```bash
# After fresh Fedora install (linux partition nvme0n1p9 auto-mounts at /run/media/r4mzy/linux/)
sudo /run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh
```
Restores GRUB, thermald, tuned, modprobe.d, Plymouth theme, and installs disable-turbo service in one command.

### Commit to Git
```bash
./commit-backup.sh
```

### Push to GitHub
```bash
git remote add origin https://github.com/YOUR_USERNAME/config-fedora-kde.git
git push -u origin main
```

## ⚠️ Restore Notes

1. **Log out and back in** after restore for all changes to take effect
2. **Video wallpapers** are already backed up to `/run/media/r4mzy/linux/wallpaper/` (survives DATA partition wipe) - config references `silver-dragon.3840x2160.mp4`
3. **Lockscreen wallpaper** is backed up to `/run/media/r4mzy/linux/wallpaper-lockscreen/lockscreen-r1999-frame.jpg` - config updated to point there
4. **KDE Connect certificates** are NOT backed up (security) - re-pair devices after restore
5. **Large theme/icon packages** (look-and-feel, desktoptheme, icons, aurorae, sddm) are excluded from git - reinstall from:
   - [store.kde.org](https://store.kde.org)
   - [GitHub releases](https://github.com/EliverLara)
   - [Plasma Store](https://plasma.kde.org)

## 📋 Pre-Restore Requirements (Install First)

Before running `./restore-kde.sh`, ensure these are installed on the target system:

### Required Packages (Fedora)
```bash
# Core Plasma
sudo dnf install plasma-workspace plasma-desktop kde-gtk-config \
  plasma-nm powerdevil kscreen kwin wayland \
  konsole dolphin kate gwenview okular spectacle \
  kde-cli-tools systemsettings kinfocenter

# KWin effects & tiling (already in plasma-workspace)
# Video wallpaper dependencies
sudo dnf install mpv ffmpeg

# Qt6 config tool
sudo dnf install qt6ct

# GTK theming
sudo dnf install breeze-gtk breeze-icon-theme

# Font (used in config)
sudo dnf install google-noto-sans-fonts

# Plymouth boot theme
sudo dnf install plymouth
```

### Custom Plasmoids (Install via Plasma Store or manually)
| Plasmoid | Install Method |
|----------|----------------|
| **Modern Clock** | Plasma Store → "Modern Clock" atau `kpackagetool6 -t Plasma/Applet --install com.github.prayag2.modernclock` |
| **KDE Control Station** | Plasma Store → "KDE Control Station" atau GitHub: `EliverLara/kde-control-station` |
| **Andromeda Launcher** | Plasma Store → "Andromeda Launcher" atau GitHub: `EliverLara/AndromedaLauncher` |
| **Panel Colorizer** | Plasma Store → "Panel Colorizer" atau GitHub: `luisbocanegra/plasma-panel-colorizer` |
| **Smart Video Wallpaper** | GitHub: `luisbocanegra/smart-video-wallpaper` (belum di Plasma Store) |

### Themes & Icons (Install manually - not in repos)
```bash
# Sweet-Mars Look & Feel (from EliverLara)
# Download from: https://github.com/EliverLara/Sweet-KDE
# Extract to ~/.local/share/plasma/look-and-feel/

# Win11-black-dark Icons
# Download from: https://github.com/vinceliuice/Win11-icon-theme
# Run: ./install.sh -t dark

# Ant-Dark / Candy Icons
# From store.kde.org or GitHub

# Aurorae Themes (Sweet, Sweet-Mars)
# Download from store.kde.org → "Aurorae Themes"
```

### Systemd User Services (Auto-restored)
The backup includes custom service overrides in `systemd/user-overrides/`:
- `user/wallpaper-selector.service` - Custom wallpaper daemon
- `user/plasma-plasmashell.service.d/splash-delay.conf` - Splash screen delay
- `user/xdg-desktop-autostart.target.d/wait-plasma.conf` - Wait for Plasma ready
- `user/app-.service.d/wait-plasmashell.conf` - Wait for plasmashell before app autostart

These will be restored automatically by `./restore-kde.sh`.

### Video Wallpaper Files
```bash
# All video wallpapers are already backed up to /run/media/r4mzy/linux/wallpaper/
# No manual copy needed - they survive the DATA partition wipe
ls /run/media/r4mzy/linux/wallpaper/
# Contains: silver-dragon.3840x2160.mp4, vagabon-miyamoto-musashi.1920x1080.mp4, and 14 others

# Current config uses: silver-dragon.3840x2160.mp4
# To change, edit ~/.config/plasma-org.kde.plasma.desktop-appletsrc or use Wallpaper Selector
```

### Plymouth Boot Theme (System-wide, Auto-Restored via Power Config)
**Theme files (456 MB)** are backed up to **shared ext4 partition** (`/run/media/r4mzy/linux/my-config-backup/plymouth/`), NOT in git.

**Config only** (`plymouthd.conf`) is in git at `kde-backup/config/plymouth/plymouthd.conf`.

The `restore-power-config.sh` now handles Plymouth automatically:
```bash
# Included in: sudo /run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh
# 1. Checks if theme exists in /usr/share/plymouth/themes/huntShowdown-plymouth
# 2. If not, restores from ext4 backup (/run/media/r4mzy/linux/my-config-backup/plymouth/)
# 3. If backup missing, shows manual download instructions
# 4. Applies plymouthd.conf and regenerates initramfs
```

**Manual fallback** (if backup unavailable):
```bash
cd /tmp && git clone https://github.com/adi1090x/huntShowdown-plymouth.git
sudo cp -r huntShowdown-plymouth /usr/share/plymouth/themes/
sudo plymouth-set-default-theme -R huntShowdown-plymouth
sudo dracut -f
```

## 🚀 Complete Post-Reinstall Restore Procedure

Follow these steps in order after a fresh Fedora KDE install:

### 0. Restore System Power Config (FIRST - before KDE)
```bash
# linux partition (nvme0n1p9) usually auto-mounts at /run/media/r4mzy/linux/
# Verify backup exists:
ls /run/media/r4mzy/linux/my-config-backup/power/

# Restore power management (GRUB, thermald, tuned, no_turbo, Plymouth)
sudo /run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh
# → Follow prompts, then REBOOT when asked
```

### 1. Mount Persistent Partition
```bash
# The linux partition (nvme0n1p9) should auto-mount at /run/media/r4mzy/linux/
# Verify backup exists:
ls /run/media/r4mzy/linux/opencode-linux-project/config-fedora/kde-backup/
```

### 2. Install Required Packages
```bash
# Core Plasma + dependencies
sudo dnf install plasma-workspace plasma-desktop kde-gtk-config \
  plasma-nm powerdevil kscreen kwin wayland \
  konsole dolphin kate gwenview okular spectacle \
  kde-cli-tools systemsettings kinfocenter

# Video wallpaper
sudo dnf install mpv ffmpeg

# Qt6 config
sudo dnf install qt6ct

# GTK theming
sudo dnf install breeze-gtk breeze-icon-theme

# Font
sudo dnf install google-noto-sans-fonts

# Plymouth
sudo dnf install plymouth
```

### 3. Install Custom Plasmoids (6 total)
| Plasmoid | Install Method |
|----------|----------------|
| **Modern Clock** | Plasma Store → "Modern Clock" atau `kpackagetool6 -t Plasma/Applet --install com.github.prayag2.modernclock` |
| **KDE Control Station** | Plasma Store → "KDE Control Station" atau GitHub: `EliverLara/kde-control-station` |
| **Andromeda Launcher** | Plasma Store → "Andromeda Launcher" atau GitHub: `EliverLara/AndromedaLauncher` |
| **Panel Colorizer** | Plasma Store → "Panel Colorizer" atau GitHub: `luisbocanegra/plasma-panel-colorizer` |
| **Command Output** | Plasma Store → "Command Output" atau GitHub: `zren/plasma-commandoutput` |
| **Audio Visualizer** | Plasma Store → "Audio Visualizer" atau GitHub: `luisbocanegra/audio-visualizer` |
| **Smart Video Wallpaper** | GitHub: `luisbocanegra/smart-video-wallpaper` (belum di Plasma Store) |

### 4. Install Themes & Icons (Manual)
```bash
# Sweet-Mars Look & Feel
# Download: https://github.com/EliverLara/Sweet-KDE
# Extract to ~/.local/share/plasma/look-and-feel/

# Win11-black-dark Icons
# Download: https://github.com/vinceliuice/Win11-icon-theme
# Run: ./install.sh -t dark

# Aurorae Themes (Sweet, Sweet-Mars)
# Download from store.kde.org → "Aurorae Themes"
```

### 5. Run Restore Script
```bash
cd /run/media/r4mzy/linux/opencode-linux-project/config-fedora
./restore-kde.sh
# Confirm overwrite when prompted
# Confirm post-restore actions (restart plasmashell, reload KWin, update caches)
```

### 6. Logout / Reboot
```bash
# Required for all changes to take effect
reboot
```

### 7. Restore Plymouth Boot Theme (sudo required)
```bash
sudo cp -r kde-backup/config/plymouth/themes/huntShowdown-plymouth /usr/share/plymouth/themes/
sudo cp kde-backup/config/plymouth/plymouthd.conf /etc/plymouth/plymouthd.conf
sudo plymouth-set-default-theme -R huntShowdown-plymouth
sudo dracut -f  # regenerate initramfs
```

### 8. Re-pair KDE Connect Devices
- Certificates are NOT backed up (security)
- Open KDE Connect on phone/desktop and pair again

---

### Verification Checklist After Restore
- [ ] All 6 custom plasmoids appear in "Add Widgets"
- [ ] Panel 1 (Top): Kickoff → Colorizer → Spacers → Clock → Battery → Tray
- [ ] Panel 2 (Bottom): Colorizer → Icons-Only Task Manager (5 launchers)
- [ ] KWin effects enabled: Cube, Magic Lamp, Wobbly, Translucency, Overview, Grid
- [ ] Tiling works: Meta+T opens editor, 3-zone layout on all 4 desktops
- [ ] Shortcuts work: Meta+W, Meta+G, Meta+D, Meta+M, Meta+C
- [ ] Video wallpaper plays on desktop (1920x1080 & 3840x2160 variants)
- [ ] Lockscreen shows custom wallpaper (lockscreen-r1999-frame.jpg)
- [ ] Splash screen: fork-fastfetch-splash selected in System Settings
- [ ] Boot screen: Plymouth huntShowdown-plymouth animated
- [ ] GTK apps use Breeze theme + Win11 icons
- [ ] Konsole shows fastfetch on startup
- [ ] Fastfetch shows custom logo (combined-logo.png)
- [ ] Systemd: `systemctl --user status wallpaper-selector`

## 📋 Systemd Services Managed

- `user/wallpaper-selector.service` - Custom wallpaper selector daemon
- `user/plasma-plasmashell.service.d/splash-delay.conf` - Delayed plasmashell start for splash
- `user/xdg-desktop-autostart.target.d/wait-plasma.conf` - Wait for Plasma before autostart
- `user/app-.service.d/wait-plasmashell.conf` - Wait for plasmashell before app autostart

## 🖥️ Three Screen Layers

| Layer | Type | Config | Restore |
|-------|------|--------|---------|
| **Lock Screen** | KDE Plasma (user) | `~/.config/kscreenlockerrc` + `/run/media/r4mzy/linux/wallpaper-lockscreen/lockscreen-r1999-frame.jpg` | Auto via `./restore-kde.sh` |
| **Splash Screen** | KDE Plasma (login) | `~/.local/share/plasma/splash/fork-fastfetch-splash/` | Auto via `./restore-kde.sh` |
| **Boot Screen** | Plymouth (system) | `/etc/plymouth/plymouthd.conf` + `/usr/share/plymouth/themes/huntShowdown-plymouth/` | **Manual (sudo required)** |

## 🖥️ Tested On

- Fedora Linux 41 (KDE Plasma 6.2+)
- Kernel 6.11+
- Wayland session

## 📝 License

Personal configuration backup - themes and plasmoids retain their original licenses (GPLv3, MIT, etc.)

## 📚 Related Documents

- **[ANALISIS-KONFIGURASI-LENGKAP.md](ANALISIS-KONFIGURASI-LENGKAP.md)** — Comprehensive analysis of all configs (KDE + system power + missing configs)
- **Power Config Scripts** — `backup-power-config.sh` / `restore-power-config.sh` (system-level, stored on shared NTFS DATA partition)