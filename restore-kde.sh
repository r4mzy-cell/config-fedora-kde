#!/usr/bin/env bash
# =============================================================================
# KDE Plasma Configuration Restore Script for Fedora
# Restores all KDE Plasma settings from backup
# =============================================================================

set -euo pipefail

# Configuration
REPO_DIR="/run/media/r4mzy/linux/opencode-linux-project/config-fedora"
BACKUP_DIR="$REPO_DIR/kde-backup"
LOG_FILE="$BACKUP_DIR/logs/restore-$(date +"%Y-%m-%d_%H-%M-%S").log"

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

# Check backup exists
if [[ ! -d "$BACKUP_DIR" ]]; then
    error "Backup directory not found: $BACKUP_DIR"
    exit 1
fi

# Find latest backup or use specified
LATEST_BACKUP=""
if [[ $# -gt 0 ]]; then
    # Use specified backup timestamp
    if [[ -d "$BACKUP_DIR/../kde-backup-$1" ]]; then
        BACKUP_DIR="$BACKUP_DIR/../kde-backup-$1"
    else
        error "Specified backup not found: $1"
        exit 1
    fi
else
    # Use current backup dir
    :
fi

# Confirm
confirm() {
    read -r -p "$(echo -e "${YELLOW}$1 [y/N]${NC} ")" response
    [[ "$response" =~ ^[Yy]$ ]]
}

# =============================================================================
# RESTORE FUNCTIONS
# =============================================================================

restore_kde_config() {
    log "Restoring ~/.config KDE Plasma settings..."

    local src="$BACKUP_DIR/config"
    local dst="$HOME/.config"

    if [[ ! -d "$src" ]]; then
        warn "No config backup found"
        return
    fi

    # Backup current configs first
    local backup_current="$HOME/.config.backup.$(date +%s)"
    mkdir -p "$backup_current"
    log "Backing up current configs to: $backup_current"

    # List of configs to restore
    local configs=(
        "kdeglobals"
        "kglobalshortcutsrc"
        "kwinrc"
        "kwinoutputconfig.json"
        "kwinrulesrc"
        "kscreenlockerrc"
        "plasmarc"
        "plasmanotifyrc"
        "kded5rc"
        "kdeconnect"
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
        "plasma-org.kde.plasma.desktop-appletsrc"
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

    for pattern in "${configs[@]}"; do
        if compgen -G "$src/$pattern" > /dev/null; then
            # Backup current
            if compgen -G "$dst/$pattern" > /dev/null; then
                cp -r "$dst"/$pattern "$backup_current/" 2>/dev/null || true
            fi
            # Restore
            cp -r "$src"/$pattern "$dst/" 2>/dev/null && info "  Restored: $pattern" || warn "  Failed: $pattern"
        fi
    done

    # GTK/Qt theming
    for dir in "gtk-3.0" "gtk-4.0"; do
        if [[ -d "$src/$dir" ]]; then
            if [[ -d "$dst/$dir" ]]; then
                cp -r "$dst/$dir" "$backup_current/" 2>/dev/null || true
            fi
            cp -r "$src/$dir" "$dst/" && info "  Restored: $dir"
        fi
    done

    for file in "Trolltech.conf" "qt5ct.conf" "qt6ct.conf"; do
        if [[ -f "$src/$file" ]]; then
            [[ -f "$dst/$file" ]] && cp "$dst/$file" "$backup_current/" 2>/dev/null || true
            cp "$src/$file" "$dst/" && info "  Restored: $file"
        fi
    done

    # Autostart
    if [[ -d "$src/autostart" ]]; then
        [[ -d "$dst/autostart" ]] && cp -r "$dst/autostart" "$backup_current/" 2>/dev/null || true
        cp -r "$src/autostart" "$dst/" && info "  Restored: autostart/"
    fi

    # Environment
    if [[ -d "$src/plasma-workspace/env" ]]; then
        mkdir -p "$dst/plasma-workspace"
        [[ -d "$dst/plasma-workspace/env" ]] && cp -r "$dst/plasma-workspace/env" "$backup_current/plasma-workspace/" 2>/dev/null || true
        cp -r "$src/plasma-workspace/env" "$dst/plasma-workspace/" && info "  Restored: plasma-workspace/env"
    fi
    if [[ -d "$src/environment.d" ]]; then
        [[ -d "$dst/environment.d" ]] && cp -r "$dst/environment.d" "$backup_current/" 2>/dev/null || true
        cp -r "$src/environment.d" "$dst/" && info "  Restored: environment.d"
    fi

    # Fontconfig
    if [[ -d "$src/fontconfig" ]]; then
        [[ -d "$dst/fontconfig" ]] && cp -r "$dst/fontconfig" "$backup_current/" 2>/dev/null || true
        cp -r "$src/fontconfig" "$dst/" && info "  Restored: fontconfig"
    fi

    # Fastfetch config
    if [[ -d "$src/fastfetch" ]]; then
        [[ -d "$dst/fastfetch" ]] && cp -r "$dst/fastfetch" "$backup_current/" 2>/dev/null || true
        cp -r "$src/fastfetch" "$dst/" && info "  Restored: fastfetch/"
    fi

    # Plymouth theme config (theme files restored by restore-power-config.sh from ext4 partition)
    if [[ -d "$src/plymouth/themes" ]]; then
        # Restore only plymouthd.conf (theme files handled by system-level restore)
        cp "$src/plymouth/plymouthd.conf" "$HOME/.config/plymouth/plymouthd.conf" 2>/dev/null
        info "  Restored: plymouthd.conf (to ~/.config/plymouth/)"
        info "  ℹ️  Full theme restore: sudo /run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh"
    fi

    log "KDE config restore complete"
}

restore_local_share() {
    log "Restoring ~/.local/share Plasma data..."

    local src="$BACKUP_DIR/local-share"
    local dst="$HOME/.local/share"

    if [[ ! -d "$src" ]]; then
        warn "No local-share backup found"
        return
    fi

    local backup_current="$HOME/.local/share.backup.$(date +%s)"
    mkdir -p "$backup_current"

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
            local parent_dir=$(dirname "$dir")
            local name=$(basename "$dir")

            mkdir -p "$dst/$parent_dir"

            # Backup current
            if [[ -d "$dst/$dir" ]]; then
                mkdir -p "$backup_current/$parent_dir"
                cp -r "$dst/$dir" "$backup_current/$parent_dir/" 2>/dev/null || true
            fi

            # Restore
            cp -r "$src/$dir" "$dst/$parent_dir/" && info "  Restored: $dir" || warn "  Failed: $dir"
        fi
    done

    # KDE Connect config only (not certificates)
    if [[ -f "$src/kdeconnect/config" ]]; then
        mkdir -p "$dst/kdeconnect"
        [[ -f "$dst/kdeconnect/config" ]] && cp "$dst/kdeconnect/config" "$backup_current/kdeconnect/" 2>/dev/null || true
        cp "$src/kdeconnect/config" "$dst/kdeconnect/" && info "  Restored: kdeconnect/config"
    fi

    log "Local share restore complete"
}

restore_systemd() {
    log "Restoring systemd user services..."

    local src="$BACKUP_DIR/systemd"

    if [[ ! -d "$src" ]]; then
        warn "No systemd backup found"
        return
    fi

    # Restore user service overrides
    if [[ -d "$src/user-overrides" ]]; then
        mkdir -p "$HOME/.config/systemd/user"
        cp -r "$src/user-overrides/"* "$HOME/.config/systemd/user/" 2>/dev/null && info "  Restored: systemd user overrides"
        systemctl --user daemon-reload && info "  Reloaded systemd user daemon"
    fi

    # Enable services from list (optional - commented out by default for safety)
    if [[ -f "$src/enabled-services.txt" ]]; then
        info "Enabled services list available at: $src/enabled-services.txt"
        info "To enable them, run: xargs -a $src/enabled-services.txt systemctl --user enable"
        # Uncomment below to auto-enable (use with caution)
        # xargs -a "$src/enabled-services.txt" systemctl --user enable 2>/dev/null && info "  Enabled services from list"
    fi

    log "Systemd restore complete"
}

restore_shell() {
    log "Restoring shell configuration..."

    local src="$BACKUP_DIR/shell"
    local dst="$HOME"

    if [[ ! -d "$src" ]]; then
        warn "No shell backup found"
        return
    fi

    local backup_current="$HOME/.shell-backup.$(date +%s)"
    mkdir -p "$backup_current"

    local shell_files=(
        ".bashrc"
        ".bash_profile"
        ".bash_aliases"
        ".bash_logout"
        ".zshrc"
        ".zprofile"
        ".profile"
    )

    for file in "${shell_files[@]}"; do
        if [[ -f "$src/$file" ]]; then
            [[ -f "$dst/$file" ]] && cp "$dst/$file" "$backup_current/" 2>/dev/null || true
            cp "$src/$file" "$dst/" && info "  Restored: $file"
        fi
    done

    # .bashrc.d
    if [[ -d "$src/.bashrc.d" ]]; then
        [[ -d "$dst/.bashrc.d" ]] && cp -r "$dst/.bashrc.d" "$backup_current/" 2>/dev/null || true
        cp -r "$src/.bashrc.d" "$dst/" && info "  Restored: .bashrc.d/"
    fi

    # Fish
    if [[ -d "$src/fish" ]]; then
        [[ -d "$HOME/.config/fish" ]] && cp -r "$HOME/.config/fish" "$backup_current/fish" 2>/dev/null || true
        mkdir -p "$HOME/.config"
        cp -r "$src/fish" "$HOME/.config/" && info "  Restored: fish/"
    fi

    log "Shell restore complete"
}

# =============================================================================
# POST-RESTORE ACTIONS
# =============================================================================

post_restore() {
    log "Running post-restore actions..."

    # Reload KDE config
    if command -v kquitapp6 >/dev/null 2>&1; then
        kquitapp6 plasmashell 2>/dev/null && sleep 1 && kstart5 plasmashell 2>/dev/null && info "  Restarted plasmashell"
    elif command -v kquitapp5 >/dev/null 2>&1; then
        kquitapp5 plasmashell 2>/dev/null && sleep 1 && kstart5 plasmashell 2>/dev/null && info "  Restarted plasmashell"
    else
        warn "Could not restart plasmashell - please log out and back in"
    fi

    # Reload KWin
    if command -v kwin_x11 >/dev/null 2>&1; then
        kwin_x11 --replace &>/dev/null &
        info "  Triggered KWin reload (X11)"
    elif command -v kwin_wayland >/dev/null 2>&1; then
        kwin_wayland --replace &>/dev/null &
        info "  Triggered KWin reload (Wayland)"
    fi

    # Update font cache
    fc-cache -f >/dev/null 2>&1 && info "  Updated font cache"

    # Update icon cache
    for dir in "$HOME/.local/share/icons"/*/; do
        [[ -d "$dir" ]] && gtk-update-icon-cache -f -t "$dir" >/dev/null 2>&1 || true
    done
    info "  Updated icon caches"

    log "Post-restore actions complete"
    info "IMPORTANT: Log out and back in (or reboot) for all changes to take effect"
}

# =============================================================================
# MAIN RESTORE
# =============================================================================

main_restore() {
    log "=== Starting KDE Plasma Restore ==="
    log "Backup source: $BACKUP_DIR"

    if ! confirm "This will OVERWRITE your current KDE Plasma configuration. Continue?"; then
        log "Restore cancelled"
        exit 0
    fi

    restore_kde_config
    restore_local_share
    restore_systemd
    restore_shell

    if confirm "Run post-restore actions (restart plasmashell, reload KWin, update caches)?"; then
        post_restore
    fi

    log "=== Restore Complete ==="
    info "Log saved to: $LOG_FILE"
    info "Previous configs backed up to: \$HOME/.config.backup.* and \$HOME/.local/share.backup.*"
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main_restore "$@"
fi