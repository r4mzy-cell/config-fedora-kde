#!/bin/bash
# ============================================
# KDE Plasma Config Restore Script
# Restores all KDE Plasma configuration from this repo
# ============================================

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"

echo "🔄 Restoring KDE Plasma configuration from $REPO_DIR"
echo ""
echo "⚠️  This will OVERWRITE your current KDE Plasma configuration!"
echo "    Make sure you have a backup if needed."
echo ""
read -p "Continue? (y/N) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
fi

# Function to copy with directory creation
copy_file() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -f "$src" ]]; then
        cp "$src" "$dst"
        echo "  ✅ Restored: $dst"
    else
        echo "  ⚠️  Not found in repo: $src"
    fi
}

copy_dir() {
    local src="$1"
    local dst="$2"
    if [[ -d "$src" ]]; then
        mkdir -p "$(dirname "$dst")"
        cp -r "$src" "$dst"
        echo "  ✅ Restored: $dst/"
    else
        echo "  ⚠️  Not found in repo: $src/"
    fi
}

# ============ ~/.config ============
echo "📁 Restoring ~/.config..."

copy_file "$REPO_DIR/.config/plasma-org.kde.plasma.desktop-appletsrc" "$HOME_DIR/.config/plasma-org.kde.plasma.desktop-appletsrc"
copy_file "$REPO_DIR/.config/kwinrc" "$HOME_DIR/.config/kwinrc"
copy_file "$REPO_DIR/.config/kwinrulesrc" "$HOME_DIR/.config/kwinrulesrc"
copy_file "$REPO_DIR/.config/kdeglobals" "$HOME_DIR/.config/kdeglobals"
copy_file "$REPO_DIR/.config/plasmashellrc" "$HOME_DIR/.config/plasmashellrc"
copy_file "$REPO_DIR/.config/kglobalshortcutsrc" "$HOME_DIR/.config/kglobalshortcutsrc"
copy_file "$REPO_DIR/.config/gtk-3.0/settings.ini" "$HOME_DIR/.config/gtk-3.0/settings.ini"
copy_file "$REPO_DIR/.config/gtk-4.0/settings.ini" "$HOME_DIR/.config/gtk-4.0/settings.ini"
copy_file "$REPO_DIR/.config/qt6ct/qt6ct.conf" "$HOME_DIR/.config/qt6ct/qt6ct.conf"
copy_file "$REPO_DIR/.config/xsettingsd/xsettingsd.conf" "$HOME_DIR/.config/xsettingsd/xsettingsd.conf"
copy_file "$REPO_DIR/.config/kwinoutputconfig.json" "$HOME_DIR/.config/kwinoutputconfig.json"
copy_file "$REPO_DIR/.config/kdeconnect/config" "$HOME_DIR/.config/kdeconnect/config"
copy_file "$REPO_DIR/.config/konsolerc" "$HOME_DIR/.config/konsolerc"
copy_file "$REPO_DIR/.config/spectaclerc" "$HOME_DIR/.config/spectaclerc"
copy_file "$REPO_DIR/.config/dolphinrc" "$HOME_DIR/.config/dolphinrc"
copy_file "$REPO_DIR/.config/kactivitymanagerdrc" "$HOME_DIR/.config/kactivitymanagerdrc"
copy_file "$REPO_DIR/.config/bluedevilglobalrc" "$HOME_DIR/.config/bluedevilglobalrc"
copy_file "$REPO_DIR/.config/powermanagementprofilesrc" "$HOME_DIR/.config/powermanagementprofilesrc"
copy_file "$REPO_DIR/.config/.bashrc" "$HOME_DIR/.bashrc"

# Autostart
copy_file "$REPO_DIR/.config/autostart/9router.desktop" "$HOME_DIR/.config/autostart/9router.desktop"

# Systemd user services
copy_file "$REPO_DIR/.config/systemd/user/wallpaper-selector.service" "$HOME_DIR/.config/systemd/user/wallpaper-selector.service"

# ============ ~/.local/share ============
echo ""
echo "📁 Restoring ~/.local/share..."

# Plasmoids
copy_dir "$REPO_DIR/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer" "$HOME_DIR/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer"
copy_dir "$REPO_DIR/.local/share/plasma/plasmoids/com.github.prayag2.modernclock" "$HOME_DIR/.local/share/plasma/plasmoids/com.github.prayag2.modernclock"

# Wallpapers
copy_dir "$REPO_DIR/.local/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn" "$HOME_DIR/.local/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn"

# Icons
copy_dir "$REPO_DIR/.local/share/icons/Win11-black" "$HOME_DIR/.local/share/icons/Win11-black"
copy_dir "$REPO_DIR/.local/share/icons/Win11-black-dark" "$HOME_DIR/.local/share/icons/Win11-black-dark"

# Applications
copy_file "$REPO_DIR/.local/share/applications/wallpaper-selector.desktop" "$HOME_DIR/.local/share/applications/wallpaper-selector.desktop"
copy_file "$REPO_DIR/.local/share/applications/net.local.launch.sh.desktop" "$HOME_DIR/.local/share/applications/net.local.launch.sh.desktop"

# Konsole profiles (if any)
if [[ -d "$REPO_DIR/.local/share/konsole" ]]; then
    copy_dir "$REPO_DIR/.local/share/konsole" "$HOME_DIR/.local/share/konsole"
fi

# ============ Custom scripts ============
if [[ -d "$REPO_DIR/.local/bin" ]]; then
    copy_dir "$REPO_DIR/.local/bin" "$HOME_DIR/.local/bin"
fi

# ============ Post-restore ============
echo ""
echo "🔧 Running post-restore steps..."

# Reload systemd user daemon
systemctl --user daemon-reload 2>/dev/null && echo "  ✅ systemd user daemon reloaded"

# Enable and start wallpaper-selector service
if [[ -f "$HOME_DIR/.config/systemd/user/wallpaper-selector.service" ]]; then
    systemctl --user enable wallpaper-selector.service 2>/dev/null && echo "  ✅ wallpaper-selector.service enabled"
    systemctl --user start wallpaper-selector.service 2>/dev/null && echo "  ✅ wallpaper-selector.service started"
fi

# Update desktop database
update-desktop-database "$HOME_DIR/.local/share/applications/" 2>/dev/null && echo "  ✅ Desktop database updated"

# Update icon cache
gtk-update-icon-cache -f "$HOME_DIR/.local/share/icons/Win11-black" 2>/dev/null && echo "  ✅ Win11-black icon cache updated"
gtk-update-icon-cache -f "$HOME_DIR/.local/share/icons/Win11-black-dark" 2>/dev/null && echo "  ✅ Win11-black-dark icon cache updated"

# Restart plasmashell to apply panel config (optional - user can do manually)
echo ""
echo "⚠️  IMPORTANT: To fully apply panel/widget changes, restart Plasma:"
echo "    kquitapp5 plasmashell && kstart5 plasmashell"
echo "    OR log out and log back in"
echo ""

echo "✅ Restore complete!"
echo ""
echo "📋 Summary of restored components:"
echo "  • Panel layout & widgets (plasma-org.kde.plasma.desktop-appletsrc)"
echo "  • KWin effects & rules (kwinrc, kwinrulesrc)"
echo "  • Color scheme, icons, fonts (kdeglobals, gtk-*, xsettingsd)"
echo "  • Global shortcuts (kglobalshortcutsrc)"
echo "  • Panel appearance (plasmashellrc, panel-colorizer presets)"
echo "  • Custom plasmoids (panel-colorizer, modernclock)"
echo "  • Video wallpaper plugin"
echo "  • Win11 icon themes"
echo "  • Systemd service (wallpaper-selector)"
echo "  • Autostart entries"
echo "  • App configs (konsole, dolphin, spectacle, bluetooth, power)"
echo "  • Shell config (.bashrc with fastfetch)"