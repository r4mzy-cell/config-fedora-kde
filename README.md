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