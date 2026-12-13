# KDE Plasma Configuration Backup

Complete backup of KDE Plasma 6 configuration for Fedora Linux. Restores **100% identical** desktop environment including panel, widgets, effects, themes, shortcuts, and custom plasmoids.

## 📸 Screenshots

*Add screenshots here after restore*

## ✨ What's Included

### Core KDE Configuration (`~/.config/`)
| File | Description |
|------|-------------|
| `plasma-org.kde.plasma.desktop-appletsrc` | **Complete panel layout**: top panel with Kickoff launcher, Icon Tasks, Digital Clock, Panel Colorizer, Modern Clock widget on desktop |
| `kwinrc` | **KWin effects**: Cube, Wobbly Windows, Overview, Grid View, Tiling (3-column), Electric Borders |
| `kwinrulesrc` | Window rules (empty - ready for custom rules) |
| `kdeglobals` | **Color scheme**: Fedora Dark, **Icons**: Win11-black-dark, **Fonts**: Noto Sans 10pt, WM colors |
| `plasmashellrc` | Panel settings: floating, opacity, visibility, thickness for multiple panels |
| `kglobalshortcutsrc` | **All global shortcuts**: Meta+M (wallpaper), Meta+W (overview), Meta+G (grid), Meta+T (tiling), Meta+1-9 (tasks), Meta+Arrow (quick tile), Meta+Ctrl+Arrow (virtual desktops) |
| `kwinoutputconfig.json` | Monitor config: 1920x1080, scale 1, VRR off, HDR off, sRGB |

### GTK/Qt Theming
| File | Description |
|------|-------------|
| `gtk-3.0/settings.ini` | GTK3: Breeze-Dark theme, Win11-black-dark icons, Breeze cursors |
| `gtk-4.0/settings.ini` | GTK4: Same as GTK3 |
| `qt6ct/qt6ct.conf` | Qt6 theme config |
| `xsettingsd/xsettingsd.conf` | XSettings daemon sync for theme/cursor/font |

### Custom Plasmoids (`~/.local/share/plasma/plasmoids/`)
| Plasmoid | Description |
|----------|-------------|
| `luisbocanegra.panel.colorizer` | **Panel Colorizer v8.3.0** with **35 presets** (Transparent, Blur, Neon, Dock, Carbon, etc.) - currently using **Transparent** preset with 70% opacity |
| `com.github.prayag2.modernclock` | **Modern Clock v1.0.0** - stylish desktop clock with custom fonts/colors |

### Video Wallpaper (`~/.local/share/plasma/wallpapers/`)
| Plugin | Description |
|--------|-------------|
| `luisbocanegra.smart.video.wallpaper.reborn` | Smart Video Wallpaper Reborn - plays video wallpapers with day/night cycle support |

### Icon Themes (`~/.local/share/icons/`)
| Theme | Description |
|-------|-------------|
| `Win11-black` | Windows 11 style icons (light variant) |
| `Win11-black-dark` | **Active** - Windows 11 style icons (dark variant) |

### Systemd & Autostart
| File | Description |
|------|-------------|
| `systemd/user/wallpaper-selector.service` | Auto-starts Wallpaper Strip Selector HTTP server |
| `autostart/9router.desktop` | 9Router API proxy tray app |

### Applications (`~/.local/share/applications/`)
| File | Description |
|------|-------------|
| `wallpaper-selector.desktop` | Launcher for Wallpaper Strip Selector (Meta+M) |
| `net.local.launch.sh.desktop` | Shortcut daemon entry for Meta+M |

### App Configurations
- `konsolerc` - Terminal (default profile)
- `spectaclerc` - Screenshot tool (saves to `~/Pictures/Screenshots/`)
- `dolphinrc` - File manager
- `kactivitymanagerdrc` - Activity manager
- `bluedevilglobalrc` - Bluetooth (paired devices preserved)
- `powermanagementprofilesrc` - Power profiles (migrated to Plasma 6)
- `kdeconnect/config` - KDE Connect (EC key algorithm)

## 🚀 Quick Start

### Restore on New Machine
```bash
# Clone the repo
git clone https://github.com/r4mzy-cell/config-fedora-kde.git
cd config-fedora-kde

# Run restore script
./restore.sh

# Restart Plasma to apply panel/widgets
kquitapp5 plasmashell && kstart5 plasmashell
# OR log out and back in
```

### Backup Current Config
```bash
cd config-fedora-kde
./backup.sh
git add -A
git commit -m "Backup: $(date '+%Y-%m-%d %H:%M')"
git push
```

## 📋 Requirements

### Packages (Fedora)
```bash
# Core KDE
sudo dnf install plasma-desktop kwin plasmashell

# Effects & Tiling
sudo dnf install kwin-effects-cube kwin-effects-wobblywindows kwin-effects-overview

# Plasmoid dependencies
sudo dnf install plasma-framework kpackage kirigami2 qt6-qtdeclarative

# Video wallpaper
sudo dnf install gstreamer1-plugins-base gstreamer1-plugins-good gstreamer1-plugins-bad-free

# Icons & Themes
sudo dnf install breeze-icon-theme

# Tools
sudo dnf install xsettingsd qt6ct
```

### Plasmoids (Auto-installed by restore)
- **Panel Colorizer**: `luisbocanegra.panel.colorizer` (from KDE Store or GitHub)
- **Modern Clock**: `com.github.prayag2.modernclock` (from KDE Store or GitHub)

### Video Wallpaper
- **Smart Video Wallpaper Reborn**: `luisbocanegra.smart.video.wallpaper.reborn` (from KDE Store)

### Icon Themes
- **Win11-black / Win11-black-dark**: Included in repo under `.local/share/icons/`

## ⌨️ Key Shortcuts

| Shortcut | Action |
|----------|--------|
| `Meta` / `Alt+F1` | Application Launcher (Kickoff) |
| `Meta+M` | Wallpaper Strip Selector |
| `Meta+W` | Overview (Present Windows) |
| `Meta+G` | Grid View |
| `Meta+T` | Toggle Tiles Editor |
| `Meta+1`..`Meta+9` | Switch to Task Manager entry 1-9 |
| `Meta+Arrow Keys` | Quick Tile (Left/Right/Top/Bottom) |
| `Meta+Shift+Arrow` | Move window to screen |
| `Meta+Ctrl+Arrow` | Switch Virtual Desktop |
| `Meta+Ctrl+Shift+Arrow` | Move window to Virtual Desktop |
| `Meta+PgUp` / `Meta+PgDown` | Maximize / Minimize |
| `Meta+D` | Peek at Desktop |
| `Meta+L` | Lock Session |
| `Meta+Q` | Activity Switcher |
| `Alt+Tab` / `Meta+Tab` | Window Switcher |
| `Alt+F4` | Close Window |
| `Meta+V` | Clipboard at Mouse |
| `Meta+Alt+P` | Cycle Panels |

## 🎨 Panel Colorizer Presets (35 Total)

Located in `.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer/contents/ui/presets/`:

**Current: `Transparent`** - Semi-transparent panel with blur, 70% opacity

**Other presets:**
- Black, Black Color Lines, Black Gray Lines
- Bliss, Bliss Light
- Blur Widgets, Blur Widgets 2
- Carbon, ChromeOS
- Default, Dock, Eclipse
- Fake Floating, Fusion, Fusion 2, Fusion 3
- Neon Lights, OG, Orbit
- Outline, Outline Accent, Outline Colors
- Pulse, Rounded Widgets, Rounded Widgets Floating
- Rubik, Skeuomorphic 2, Skeuomorphic White
- Skittles, Sky, Sleek, Solid, Translucent, White

To switch: Right-click panel → Panel Colorizer → Choose Preset

## 🖥️ Monitor Configuration

Current: **1920x1080 @ 60Hz, Scale 1.0, sRGB, VRR Off, HDR Off**

To adapt for different monitor: Edit `.config/kwinoutputconfig.json` after restore, or use KDE Display Settings.

## 🔧 Troubleshooting

### Panel not showing correctly
```bash
# Restart plasmashell
kquitapp5 plasmashell && kstart5 plasmashell
```

### Icons not updating
```bash
# Refresh icon cache
gtk-update-icon-cache -f ~/.local/share/icons/Win11-black
gtk-update-icon-cache -f ~/.local/share/icons/Win11-black-dark
```

### Video wallpaper not working
```bash
# Install gstreamer plugins
sudo dnf install gstreamer1-plugins-{base,good,bad-free,ugly-free}

# Restart wallpaper service
systemctl --user restart wallpaper-selector.service
```

### Shortcuts not working
```bash
# Reload kglobalaccel
kquitapp5 kglobalaccel5 && kstart5 kglobalaccel5
```

### Plasmoids not showing
```bash
# Reinstall plasmoids (if not in ~/.local/share/plasma/plasmoids/)
kpackagetool6 --type=Plasma/Applet --install ~/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer
kpackagetool6 --type=Plasma/Applet --install ~/.local/share/plasma/plasmoids/com.github.prayag2.modernclock
```

## 📁 Repository Structure

```
config-fedora-kde/
├── .config/
│   ├── plasma-org.kde.plasma.desktop-appletsrc
│   ├── kwinrc
│   ├── kwinrulesrc
│   ├── kdeglobals
│   ├── plasmashellrc
│   ├── kglobalshortcutsrc
│   ├── gtk-3.0/settings.ini
│   ├── gtk-4.0/settings.ini
│   ├── qt6ct/qt6ct.conf
│   ├── xsettingsd/xsettingsd.conf
│   ├── kwinoutputconfig.json
│   ├── kdeconnect/config
│   ├── konsolerc
│   ├── spectaclerc
│   ├── dolphinrc
│   ├── kactivitymanagerdrc
│   ├── bluedevilglobalrc
│   ├── powermanagementprofilesrc
│   ├── autostart/9router.desktop
│   └── systemd/user/wallpaper-selector.service
├── .local/
│   ├── share/
│   │   ├── plasma/
│   │   │   ├── plasmoids/
│   │   │   │   ├── luisbocanegra.panel.colorizer/
│   │   │   │   └── com.github.prayag2.modernclock/
│   │   │   └── wallpapers/
│   │   │       └── luisbocanegra.smart.video.wallpaper.reborn/
│   │   ├── icons/
│   │   │   ├── Win11-black/
│   │   │   └── Win11-black-dark/
│   │   └── applications/
│   │       ├── wallpaper-selector.desktop
│   │       └── net.local.launch.sh.desktop
│   └── bin/              # (empty - for custom scripts)
├── backup.sh             # Backup script
├── restore.sh            # Restore script
└── README.md             # This file
```

## 📝 Notes

- **Wallpaper video file** (`phantom-blade-zero-heart-lake.3840x2160.mp4`) is NOT included - stored at `/run/media/r4mzy/DATA/wallpaper/`. Add your own video wallpaper after restore.
- **KDE Connect certificates** (`~/.config/kdeconnect/certificate.pem`, `privateKey.pem`) are NOT backed up for security. Re-pair devices after restore.
- **Bluetooth paired devices** are stored in system-wide `/var/lib/bluetooth/` - not in user config.
- **WiFi passwords** stored in KWallet - not backed up.

## 🔗 References

- [Panel Colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer)
- [Modern Clock](https://github.com/prayag2/kde_modernclock)
- [Smart Video Wallpaper Reborn](https://github.com/luisbocanegra/smart-video-wallpaper-reborn)
- [Win11 Icon Theme](https://github.com/yeyushengfan258/Win11-icon-theme)

---

**Maintainer**: r4mzy-cell  
**Last Updated**: $(date '+%Y-%m-%d')  
**Plasma Version**: 6.x  
**Distro**: Fedora Linux