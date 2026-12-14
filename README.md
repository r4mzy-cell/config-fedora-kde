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
│   └── qt6ct/                 # Qt6 configuration
│
├── local-share/               # ~/.local/share Plasma data
│   ├── plasma/plasmoids/      # Custom plasmoids:
│   │   ├── Modern Clock (com.github.prayag2.modernclock)
│   │   ├── KDE Control Station (KdeControlStation)
│   │   ├── Andromeda Launcher (AndromedaLauncher)
│   │   └── Panel Colorizer (luisbocanegra.panel.colorizer)
│   ├── plasma/wallpapers/     # Video wallpaper (Smart Video Wallpaper Reborn)
│   ├── color-schemes/         # Custom color schemes (Sweet, Ant-Dark, etc.)
│   ├── konsole/               # Konsole profiles & color schemes
│   ├── plasma-systemmonitor/  # System Monitor layouts
│   ├── wallpaper-selector/    # Custom wallpaper selector with Qt overlay
│   └── splash/                # Boot splash themes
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
| **Panel** | Top panel with Kickoff, Modern Clock, Panel Colorizer (Sky preset), spacers, System Tray, Digital Clock, Battery |
| **Desktop** | Folder view with video wallpaper (vagabon-miyamoto-musashi.mp4) |
| **KWin Effects** | Cube, Magic Lamp, Wobbly Windows, Translucency, Overview, Grid View |
| **Shortcuts** | Meta+W (Overview), Meta+G (Grid), Meta+D (Desktop), Meta+T (Tiling), Meta+C (Cube), Meta+M (Wallpaper Selector) |
| **Tiling** | 3-zone layout (25%-50%-25%) on all 4 virtual desktops |
| **Theme** | Sweet-Mars look-and-feel, Win11-black-dark icons, Breeze GTK |
| **Color Scheme** | Sweet-Mars (dark, blue accent) |
| **Lockscreen** | Custom wallpaper (lockscreen-r1999-frame.jpg) |

## 📦 Custom Plasmoids Included

| Plasmoid | Source | Description |
|----------|--------|-------------|
| Modern Clock | [prayag2/kde_modernclock](https://github.com/prayag2/kde_modernclock) | Clean date/time display |
| KDE Control Station | [EliverLara/kde-control-station](https://github.com/EliverLara/kde-control-station) | Quick settings panel |
| Andromeda Launcher | [EliverLara/AndromedaLauncher](https://github.com/EliverLara/AndromedaLauncher) | Modern application launcher |
| Panel Colorizer | [luisbocanegra/plasma-panel-colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer) | Dynamic panel theming |
| Smart Video Wallpaper | [luisbocanegra/smart-video-wallpaper](https://github.com/luisbocanegra/smart-video-wallpaper) | Video wallpaper with day/night cycle |

## 🔧 Usage

### Backup Current Config
```bash
./backup-kde.sh
```

### Restore Config
```bash
# Interactive restore (prompts for confirmation)
./restore-kde.sh

# Or restore from specific backup timestamp
./restore-kde.sh 2026-12-14_15-08-45
```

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
2. **Video wallpaper** requires the source video file at `/run/media/r4mzy/DATA/wallpaper/vagabon-miyamoto-musashi.1920x1080.mp4`
3. **KDE Connect certificates** are NOT backed up (security) - re-pair devices after restore
4. **Large theme/icon packages** (look-and-feel, desktoptheme, icons, aurorae, sddm) are excluded from git - reinstall from:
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
- `wallpaper-selector.service` - Custom wallpaper daemon
- `plasma-plasmashell.service.d/splash-delay.conf` - Splash screen delay
- `xdg-desktop-autostart.target.d/wait-plasma.conf` - Wait for Plasma ready

These will be restored automatically by `./restore-kde.sh`.

### Video Wallpaper File
```bash
# Required at this exact path (update plasma-org.kde.plasma.desktop-appletsrc if different):
mkdir -p /run/media/r4mzy/DATA/wallpaper/
# Place: vagabon-miyamoto-musashi.1920x1080.mp4
```

### Verification Checklist After Restore
- [ ] All 4 custom plasmoids appear in "Add Widgets"
- [ ] Panel layout matches (Kickoff → Clock → Colorizer → Spacers → Tray → Clock → Battery)
- [ ] KWin effects enabled: Cube, Magic Lamp, Wobbly, Translucency, Overview, Grid
- [ ] Tiling works: Meta+T opens editor, 3-zone layout on all 4 desktops
- [ ] Shortcuts work: Meta+W, Meta+G, Meta+D, Meta+M, Meta+C
- [ ] Video wallpaper plays on desktop
- [ ] Lockscreen shows custom wallpaper
- [ ] GTK apps use Breeze theme + Win11 icons
- [ ] Konsole uses saved profile
- [ ] Systemd services: `systemctl --user status wallpaper-selector`

## 📋 Systemd Services Managed

- `wallpaper-selector.service` - Custom wallpaper selector daemon
- `plasma-plasmashell.service.d/splash-delay.conf` - Delayed plasmashell start for splash
- `xdg-desktop-autostart.target.d/wait-plasma.conf` - Wait for Plasma before autostart

## 🖥️ Tested On

- Fedora Linux 41 (KDE Plasma 6.2+)
- Kernel 6.11+
- Wayland session

## 📝 License

Personal configuration backup - themes and plasmoids retain their original licenses (GPLv3, MIT, etc.)