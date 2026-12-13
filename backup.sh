#!/bin/bash
# ============================================
# KDE Plasma Config Backup Script
# Backs up all KDE Plasma configuration to this repo
# ============================================

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"

echo "🔄 Backing up KDE Plasma configuration to $REPO_DIR"
echo ""

# Function to copy with directory creation
copy_file() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -f "$src" ]]; then
        cp "$src" "$dst"
        echo "  ✅ $src"
    else
        echo "  ⚠️  Not found: $src"
    fi
}

copy_dir() {
    local src="$1"
    local dst="$2"
    if [[ -d "$src" ]]; then
        mkdir -p "$(dirname "$dst")"
        cp -r "$src" "$dst"
        echo "  ✅ $src/"
    else
        echo "  ⚠️  Not found: $src/"
    fi
}

# ============ ~/.config ============
echo "📁 Backing up ~/.config..."

copy_file "$HOME_DIR/.config/plasma-org.kde.plasma.desktop-appletsrc" "$REPO_DIR/.config/plasma-org.kde.plasma.desktop-appletsrc"
copy_file "$HOME_DIR/.config/kwinrc" "$REPO_DIR/.config/kwinrc"
copy_file "$HOME_DIR/.config/kwinrulesrc" "$REPO_DIR/.config/kwinrulesrc"
copy_file "$HOME_DIR/.config/kdeglobals" "$REPO_DIR/.config/kdeglobals"
copy_file "$HOME_DIR/.config/plasmashellrc" "$REPO_DIR/.config/plasmashellrc"
copy_file "$HOME_DIR/.config/kglobalshortcutsrc" "$REPO_DIR/.config/kglobalshortcutsrc"
copy_file "$HOME_DIR/.config/gtk-3.0/settings.ini" "$REPO_DIR/.config/gtk-3.0/settings.ini"
copy_file "$HOME_DIR/.config/gtk-4.0/settings.ini" "$REPO_DIR/.config/gtk-4.0/settings.ini"
copy_file "$HOME_DIR/.config/qt6ct/qt6ct.conf" "$REPO_DIR/.config/qt6ct/qt6ct.conf"
copy_file "$HOME_DIR/.config/xsettingsd/xsettingsd.conf" "$REPO_DIR/.config/xsettingsd/xsettingsd.conf"
copy_file "$HOME_DIR/.config/kwinoutputconfig.json" "$REPO_DIR/.config/kwinoutputconfig.json"
copy_file "$HOME_DIR/.config/kdeconnect/config" "$REPO_DIR/.config/kdeconnect/config"
copy_file "$HOME_DIR/.config/konsolerc" "$REPO_DIR/.config/konsolerc"
copy_file "$HOME_DIR/.config/spectaclerc" "$REPO_DIR/.config/spectaclerc"
copy_file "$HOME_DIR/.config/dolphinrc" "$REPO_DIR/.config/dolphinrc"
copy_file "$HOME_DIR/.config/kactivitymanagerdrc" "$REPO_DIR/.config/kactivitymanagerdrc"
copy_file "$HOME_DIR/.config/bluedevilglobalrc" "$REPO_DIR/.config/bluedevilglobalrc"
copy_file "$HOME_DIR/.config/powermanagementprofilesrc" "$REPO_DIR/.config/powermanagementprofilesrc"
copy_file "$HOME_DIR/.bashrc" "$REPO_DIR/.config/.bashrc"

# Autostart
copy_file "$HOME_DIR/.config/autostart/9router.desktop" "$REPO_DIR/.config/autostart/9router.desktop"

# Systemd user services
copy_file "$HOME_DIR/.config/systemd/user/wallpaper-selector.service" "$REPO_DIR/.config/systemd/user/wallpaper-selector.service"

# ============ ~/.local/share ============
echo ""
echo "📁 Backing up ~/.local/share..."

# Plasmoids
copy_dir "$HOME_DIR/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer" "$REPO_DIR/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer"
copy_dir "$HOME_DIR/.local/share/plasma/plasmoids/com.github.prayag2.modernclock" "$REPO_DIR/.local/share/plasma/plasmoids/com.github.prayag2.modernclock"

# Wallpapers
copy_dir "$HOME_DIR/.local/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn" "$REPO_DIR/.local/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn"

# Icons
copy_dir "$HOME_DIR/.local/share/icons/Win11-black" "$REPO_DIR/.local/share/icons/Win11-black"
copy_dir "$HOME_DIR/.local/share/icons/Win11-black-dark" "$REPO_DIR/.local/share/icons/Win11-black-dark"

# Applications
copy_file "$HOME_DIR/.local/share/applications/wallpaper-selector.desktop" "$REPO_DIR/.local/share/applications/wallpaper-selector.desktop"
copy_file "$HOME_DIR/.local/share/applications/net.local.launch.sh.desktop" "$REPO_DIR/.local/share/applications/net.local.launch.sh.desktop"

# Konsole profiles (if any)
if [[ -d "$HOME_DIR/.local/share/konsole" ]]; then
    copy_dir "$HOME_DIR/.local/share/konsole" "$REPO_DIR/.local/share/konsole"
fi

# ============ Custom scripts ============
if [[ -d "$HOME_DIR/.local/bin" ]]; then
    copy_dir "$HOME_DIR/.local/bin" "$REPO_DIR/.local/bin"
fi

echo ""
echo "✅ Backup complete!"
echo ""
echo "📝 Next steps:"
echo "  cd $REPO_DIR"
echo "  git add -A"
echo "  git commit -m \"Backup: KDE Plasma config $(date '+%Y-%m-%d %H:%M')\""
echo "  git push"