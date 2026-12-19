#!/usr/bin/env bash
# =============================================================================
# KDE Plasma Configuration Backup Script for Fedora
# Backs up all KDE Plasma settings, themes, widgets, shortcuts, and system config
# =============================================================================

set -euo pipefail

# Configuration
REPO_DIR="/run/media/r4mzy/linux/opencode-linux-project/config-fedora"
BACKUP_DIR="$REPO_DIR/kde-backup"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="$BACKUP_DIR/logs/backup-$TIMESTAMP.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Logging
log() { echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $*" | tee -a "$LOG_FILE"; }
warn() { echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING:${NC} $*" | tee -a "$LOG_FILE"; }
error() { echo -e "${RED}[$(date '+%H:%M:%S')] ERROR:${NC} $*" | tee -a "$LOG_FILE"; }
info() { echo -e "${BLUE}[$(date '+%H:%M:%S')] INFO:${NC} $*" | tee -a "$LOG_FILE"; }

# Create directory structure
mkdir -p "$BACKUP_DIR"/{config,local-share,systemd,shell,logs,metadata}

# =============================================================================
# BACKUP FUNCTIONS
# =============================================================================

backup_kde_config() {
    log "Backing up ~/.config KDE Plasma settings..."

    local src="$HOME/.config"
    local dst="$BACKUP_DIR/config"

    # Core KDE Plasma configs
    local kde_configs=(
        "kdeglobals"
        "kglobalshortcutsrc"
        "kwinrc"
        "kwinoutputconfig.json"
        "kwinrulesrc"
        "kscreenlockerrc"
        "plasmarc"
        "plasmanotifyrc"
        "kded5rc"
        "kdeconnect/"
        "akonadi*"
        "baloo*"
        "bluedevil*"
        "discoverrc"
        "dolphinrc"
        "emaildefaults"
        "emailidentities"
        "gwenviewrc"
        "kaccessrc"
        "kactivitymanagerd*"
        "katevirc"
        "kconf_updaterc"
        "konsolerc"
        "konsolesshconfig"
        "ksplashrc"
        "ktimezonedrc"
        "kwalletrc"
        "kwinoutputconfig.json"
        "plasma-org.kde.plasma.desktop-appletsrc"
        "plasmarc"
        "powerdevilrc"
        "breezerc"
        "kcminputrc"
        "kfontinstuirc"
        "klaunchrc"
        "krunner*"
        "ksmserverrc"
        "oxygen*"
        "qt*ct*"
        "Trolltech.conf"
    )

    for pattern in "${kde_configs[@]}"; do
        if compgen -G "$src/$pattern" > /dev/null; then
            cp -r "$src"/$pattern "$dst/" 2>/dev/null && info "  Copied: $pattern" || warn "  Failed: $pattern"
        fi
    done

    # GTK/Qt theming
    if [[ -d "$src/gtk-3.0" ]]; then
        cp -r "$src/gtk-3.0" "$dst/" && info "  Copied: gtk-3.0"
    fi
    if [[ -d "$src/gtk-4.0" ]]; then
        cp -r "$src/gtk-4.0" "$dst/" && info "  Copied: gtk-4.0"
    fi
    if [[ -f "$src/Trolltech.conf" ]]; then
        cp "$src/Trolltech.conf" "$dst/" && info "  Copied: Trolltech.conf"
    fi
    if [[ -f "$src/qt5ct.conf" ]]; then
        cp "$src/qt5ct.conf" "$dst/" && info "  Copied: qt5ct.conf"
    fi
    if [[ -f "$src/qt6ct.conf" ]]; then
        cp "$src/qt6ct.conf" "$dst/" && info "  Copied: qt6ct.conf"
    fi

    # Autostart
    if [[ -d "$src/autostart" ]]; then
        cp -r "$src/autostart" "$dst/" && info "  Copied: autostart/"
    fi

    # Environment
    if [[ -d "$src/plasma-workspace/env" ]]; then
        mkdir -p "$dst/plasma-workspace"
        cp -r "$src/plasma-workspace/env" "$dst/plasma-workspace/" && info "  Copied: plasma-workspace/env"
    fi
    if [[ -d "$src/environment.d" ]]; then
        cp -r "$src/environment.d" "$dst/" && info "  Copied: environment.d"
    fi

    # Fontconfig
    if [[ -d "$src/fontconfig" ]]; then
        cp -r "$src/fontconfig" "$dst/" && info "  Copied: fontconfig"
    fi

    # Fastfetch config (custom logo, config)
    if [[ -d "$src/fastfetch" ]]; then
        cp -r "$src/fastfetch" "$dst/" && info "  Copied: fastfetch/"
    fi

    # Plymouth theme config ONLY (theme files backed up by backup-power-config.sh to ext4 partition)
    local plymouth_theme=$(grep '^Theme=' /etc/plymouth/plymouthd.conf 2>/dev/null | cut -d'=' -f2)
    if [[ -n "$plymouth_theme" && -d "/usr/share/plymouth/themes/$plymouth_theme" ]]; then
        mkdir -p "$dst/plymouth/themes/$plymouth_theme"
        # Copy ONLY config files (.plymouth, .script), exclude .git and binary frames
        for f in "/usr/share/plymouth/themes/$plymouth_theme"/*.plymouth "/usr/share/plymouth/themes/$plymouth_theme"/*.script; do
            [[ -f "$f" ]] && cp "$f" "$dst/plymouth/themes/$plymouth_theme/" && info "  Copied: $(basename "$f")"
        done
        # Also save plymouthd.conf
        cp /etc/plymouth/plymouthd.conf "$dst/plymouth/plymouthd.conf" 2>/dev/null && info "  Copied: plymouthd.conf"
        info "  ℹ️  Theme frames (456MB) backed up to ext4 partition by backup-power-config.sh"
    fi

    # Lockscreen wallpaper (copy to persistent location and update config)
    if [[ -f "$HOME/Videos/lockscreen-r1999-frame.jpg" ]]; then
        mkdir -p "/run/media/r4mzy/linux/wallpaper-lockscreen"
        cp "$HOME/Videos/lockscreen-r1999-frame.jpg" "/run/media/r4mzy/linux/wallpaper-lockscreen/" && info "  Copied: lockscreen wallpaper to persistent location"
    fi

    log "KDE config backup complete"
}

backup_local_share() {
    log "Backing up ~/.local/share Plasma data..."

    local src="$HOME/.local/share"
    local dst="$BACKUP_DIR/local-share"

    # Plasma themes, look-and-feel, plasmoids, wallpapers
    local plasma_dirs=(
        "plasma/desktoptheme"
        "plasma/look-and-feel"
        "plasma/plasmoids"
        "plasma/wallpapers"
        "plasma/splash"
        "aurorae/themes"
        "color-schemes"
        "icons"
        "wallpapers"
        "wallpaper-selector"
        "sddm/themes"
        "konsole"
        "kwin"
        "krunner"
        "plasma-systemmonitor"
    )

    for dir in "${plasma_dirs[@]}"; do
        if [[ -d "$src/$dir" ]]; then
            mkdir -p "$dst/$(dirname "$dir")"
            cp -r "$src/$dir" "$dst/$(dirname "$dir")/" && info "  Copied: $dir" || warn "  Failed: $dir"
        fi
    done

    # KDE specific
    if [[ -d "$src/kdeconnect" ]]; then
        mkdir -p "$dst/kdeconnect"
        # Only copy config, not certificates (security)
        cp "$src/kdeconnect/config" "$dst/kdeconnect/" 2>/dev/null && info "  Copied: kdeconnect/config"
    fi

    log "Local share backup complete"
}

backup_systemd() {
    log "Backing up systemd user services..."

    local dst="$BACKUP_DIR/systemd"

    # Enabled user services
    systemctl --user list-unit-files --state=enabled --no-legend 2>/dev/null | awk '{print $1}' > "$dst/enabled-services.txt" && info "  Saved enabled services list"

    # Active user services
    systemctl --user list-units --state=active --type=service --no-legend 2>/dev/null | awk '{print $1}' > "$dst/active-services.txt" && info "  Saved active services list"

    # User service overrides (custom drop-ins)
    if [[ -d "$HOME/.config/systemd/user" ]]; then
        cp -r "$HOME/.config/systemd/user" "$dst/user-overrides" && info "  Copied: systemd user overrides"
    fi

    # Timers
    systemctl --user list-timers --all --no-legend 2>/dev/null > "$dst/timers.txt" && info "  Saved timers list"

    log "Systemd backup complete"
}

backup_shell() {
    log "Backing up shell configuration..."

    local dst="$BACKUP_DIR/shell"

    # Bash
    [[ -f "$HOME/.bashrc" ]] && cp "$HOME/.bashrc" "$dst/" && info "  Copied: .bashrc"
    [[ -f "$HOME/.bash_profile" ]] && cp "$HOME/.bash_profile" "$dst/" && info "  Copied: .bash_profile"
    [[ -f "$HOME/.bash_aliases" ]] && cp "$HOME/.bash_aliases" "$dst/" && info "  Copied: .bash_aliases"
    [[ -f "$HOME/.bash_logout" ]] && cp "$HOME/.bash_logout" "$dst/" && info "  Copied: .bash_logout"

    # Bash.d directory
    if [[ -d "$HOME/.bashrc.d" ]]; then
        cp -r "$HOME/.bashrc.d" "$dst/" && info "  Copied: .bashrc.d/"
    fi

    # Zsh (if used)
    [[ -f "$HOME/.zshrc" ]] && cp "$HOME/.zshrc" "$dst/" && info "  Copied: .zshrc"
    [[ -f "$HOME/.zprofile" ]] && cp "$HOME/.zprofile" "$dst/" && info "  Copied: .zprofile"

    # Fish (if used)
    if [[ -d "$HOME/.config/fish" ]]; then
        cp -r "$HOME/.config/fish" "$dst/fish" && info "  Copied: fish/"
    fi

    # Profile
    [[ -f "$HOME/.profile" ]] && cp "$HOME/.profile" "$dst/" && info "  Copied: .profile"

    log "Shell backup complete"
}

backup_metadata() {
    log "Generating metadata..."

    local dst="$BACKUP_DIR/metadata"

    # System info
    {
        echo "# KDE Plasma Backup Metadata"
        echo "# Generated: $(date)"
        echo "# Host: $(hostname)"
        echo "# User: $(whoami)"
        echo "# Kernel: $(uname -r)"
        echo "# Plasma Version: $(plasmashell --version 2>/dev/null | head -1 || echo 'unknown')"
        echo "# KDE Frameworks: $(kf6-config --version 2>/dev/null | grep 'KDE Frameworks' | cut -d' ' -f3 || echo 'unknown')"
        echo "# Qt Version: $(qmake6 --version 2>/dev/null | head -1 | cut -d' ' -f3 || echo 'unknown')"
        echo "# Distro: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
        echo ""
        echo "## Enabled Systemd User Services"
        cat "$BACKUP_DIR/systemd/enabled-services.txt" 2>/dev/null || echo "  (none)"
        echo ""
        echo "## Installed Custom Plasmoids"
        ls -1 "$HOME/.local/share/plasma/plasmoids/" 2>/dev/null | sed 's/^/  /' || echo "  (none)"
        echo ""
        echo "## Color Schemes"
        ls -1 "$HOME/.local/share/color-schemes/" 2>/dev/null | sed 's/^/  /' || echo "  (none)"
        echo ""
        echo "## Icons"
        ls -1 "$HOME/.local/share/icons/" 2>/dev/null | sed 's/^/  /' || echo "  (none)"
        echo ""
        echo "## Aurorae Themes"
        ls -1 "$HOME/.local/share/aurorae/themes/" 2>/dev/null | sed 's/^/  /' || echo "  (none)"
        echo ""
        echo "## Look and Feel"
        ls -1 "$HOME/.local/share/plasma/look-and-feel/" 2>/dev/null | sed 's/^/  /' || echo "  (none)"
        echo ""
        echo "## Desktop Themes"
        ls -1 "$HOME/.local/share/plasma/desktoptheme/" 2>/dev/null | sed 's/^/  /' || echo "  (none)"
    } > "$dst/backup-info.txt"

    # Package list (for reference)
    rpm -qa | grep -E '(plasma|kde|kwin|breeze|oxygen|kactivity|kio|kconfig|kwidgets|kcoreaddons|kglobalaccel|knotifications|kservice|ktextwidgets|kwayland|kwindowsystem|kxmlgui|plasma-workspace|plasma-desktop|plasma-nm|powerdevil|kde-cli-tools|systemsettings|kinfocenter|konsole|dolphin|kate|gwenview|okular|spectacle|kdeconnect|bluedevil|kde-gtk-config|qt5|qt6)' | sort > "$dst/kde-packages.txt" 2>/dev/null && info "  Saved KDE package list"

    # Flatpak list
    flatpak list --app --columns=application,name,version 2>/dev/null > "$dst/flatpak-apps.txt" && info "  Saved Flatpak list"

    log "Metadata generation complete"
}

# =============================================================================
# MAIN BACKUP
# =============================================================================

main_backup() {
    log "=== Starting KDE Plasma Backup ==="
    log "Backup directory: $BACKUP_DIR"
    log "Timestamp: $TIMESTAMP"

    backup_kde_config
    backup_local_share
    backup_systemd
    backup_shell
    backup_metadata

    log "=== Backup Complete ==="
    log "Files saved to: $BACKUP_DIR"

    # Show summary
    echo ""
    info "Backup Summary:"
    du -sh "$BACKUP_DIR"/* 2>/dev/null | sort -h
    echo ""
    info "Log saved to: $LOG_FILE"
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main_backup
fi