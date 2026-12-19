#!/usr/bin/env bash
# =============================================================================
# System Power Management Config Backup Script for Fedora
# Backups GRUB, thermald, tuned, modprobe.d, Plymouth theme, and creates no_turbo systemd service
# Target: Shared ext4 partition (/run/media/r4mzy/linux/my-config-backup/power/) - nvme0n1p9
# =============================================================================

set -euo pipefail

# Configuration
SHARED_PARTITION="/run/media/r4mzy/linux"
BACKUP_ROOT="$SHARED_PARTITION/my-config-backup/power"
PLYMOUTH_BACKUP_ROOT="$SHARED_PARTITION/my-config-backup/plymouth"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="$BACKUP_ROOT/logs/backup-$TIMESTAMP.log"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Create directory structure FIRST (before logging)
mkdir -p "$BACKUP_ROOT"/{grub,thermald,tuned,modprobe.d,systemd,logs}

# Logging
log() { echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $*" | tee -a "$LOG_FILE"; }
warn() { echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING:${NC} $*" | tee -a "$LOG_FILE"; }
error() { echo -e "${RED}[$(date '+%H:%M:%S')] ERROR:${NC} $*" | tee -a "$LOG_FILE"; }
info() { echo -e "${BLUE}[$(date '+%H:%M:%S')] INFO:${NC} $*" | tee -a "$LOG_FILE"; }

# Check shared partition mounted
check_shared_partition() {
    if [[ ! -d "$SHARED_PARTITION" ]]; then
        error "Shared partition not mounted at $SHARED_PARTITION"
        error "Mount it first: sudo mount /dev/nvme0n1p4 $SHARED_PARTITION"
        exit 1
    fi
    if [[ ! -w "$SHARED_PARTITION" ]]; then
        error "No write permission on $SHARED_PARTITION"
        exit 1
    fi
    log "Shared partition OK: $SHARED_PARTITION"
}

# =============================================================================
# BACKUP FUNCTIONS
# =============================================================================

backup_grub() {
    log "Backing up GRUB config..."

    local src="/etc/default/grub"
    local dst="$BACKUP_ROOT/grub/grub"

    if [[ -f "$src" ]]; then
        cp "$src" "$dst"
        info "  ✅ GRUB config: $src → $dst"
    else
        warn "  GRUB config not found: $src"
    fi

    # Also backup grub.cfg for reference
    if [[ -f "/boot/grub2/grub.cfg" ]]; then
        cp "/boot/grub2/grub.cfg" "$BACKUP_ROOT/grub/grub.cfg.ref"
        info "  ✅ GRUB cfg (reference): /boot/grub2/grub.cfg → $BACKUP_ROOT/grub/grub.cfg.ref"
    fi
}

backup_thermald() {
    log "Backing up thermald config..."

    local src="/etc/thermald"
    local dst="$BACKUP_ROOT/thermald"

    if [[ -d "$src" ]]; then
        cp -r "$src"/* "$dst/" 2>/dev/null
        info "  ✅ Thermald config: $src → $dst"
    else
        warn "  Thermald config not found: $src"
    fi
}

backup_tuned() {
    log "Backing up tuned config..."

    local src="/etc/tuned"
    local dst="$BACKUP_ROOT/tuned"

    if [[ -d "$src" ]]; then
        # Backup entire /etc/tuned (includes active_profile, custom profiles, etc)
        cp -r "$src"/* "$dst/" 2>/dev/null
        info "  ✅ Tuned config: $src → $dst"

        # Also save active profile name explicitly
        tuned-adm active 2>/dev/null | tee "$dst/active-profile.txt" >/dev/null
        info "  ✅ Active profile saved: $(tuned-adm active 2>/dev/null | grep -o 'powersave\|balanced\|throughput-performance\|latency-performance' || echo 'unknown')"
    else
        warn "  Tuned config not found: $src"
    fi
}

backup_modprobe() {
    log "Backing up modprobe.d (custom only)..."

    local src="/etc/modprobe.d"
    local dst="$BACKUP_ROOT/modprobe.d"

    # Only backup non-default Fedora files
    # Default files: batman-adv-blacklist, firewalld-sysctls, floppy-blacklist,
    # l2tp_*, lockd, nvdimm-security, rds-blacklist, tuned.conf
    local default_files=(
        "batman-adv-blacklist.conf"
        "firewalld-sysctls.conf"
        "floppy-blacklist.conf"
        "l2tp_eth-blacklist.conf"
        "l2tp_netlink-blacklist.conf"
        "l2tp_ppp-blacklist.conf"
        "lockd.conf"
        "nvdimm-security.conf"
        "rds-blacklist.conf"
        "tuned.conf"
    )

    local has_custom=false
    for file in "$src"/*.conf; do
        [[ -f "$file" ]] || continue
        local basename_file=$(basename "$file")
        local is_default=false

        for def in "${default_files[@]}"; do
            if [[ "$basename_file" == "$def" ]]; then
                is_default=true
                break
            fi
        done

        if [[ "$is_default" == false ]]; then
            cp "$file" "$dst/"
            info "  ✅ Custom modprobe: $basename_file"
            has_custom=true
        fi
    done

    if [[ "$has_custom" == false ]]; then
        info "  ℹ️  No custom modprobe.d files (only Fedora defaults)"
        echo "# No custom modprobe.d files found" > "$dst/README.txt"
        echo "# Only Fedora default blacklist files present" >> "$dst/README.txt"
    fi
}

create_disable_turbo_service() {
    log "Creating disable-turbo systemd service..."

    local service_file="$BACKUP_ROOT/systemd/disable-turbo.service"

    cat > "$service_file" <<'EOF'
[Unit]
Description=Disable CPU Turbo Boost
After=multi-user.target
Documentation=man:intel_pstate(4)

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'echo 1 > /sys/devices/system/cpu/intel_pstate/no_turbo'
ExecStart=/bin/bash -c 'echo 0 > /sys/devices/system/cpu/cpufreq/boost'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

    info "  ✅ Created: $service_file"
    info "  ℹ️  This service disables turbo boost on both Intel (intel_pstate) and AMD (cpufreq)"
}

create_restore_script() {
    log "Creating restore-power-config.sh..."

    cat > "$BACKUP_ROOT/restore-power-config.sh" <<'RESTORE_EOF'
#!/usr/bin/env bash
# =============================================================================
# System Power Management Config Restore Script for Fedora
# Run as root: sudo /run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh
# =============================================================================

set -euo pipefail

BACKUP_ROOT="/run/media/r4mzy/linux/my-config-backup/power"
PLYMOUTH_BACKUP_ROOT="/run/media/r4mzy/linux/my-config-backup/plymouth"
PLYMOUTH_THEME_NAME="huntShowdown-plymouth"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $*"; }
warn() { echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING:${NC} $*"; }
error() { echo -e "${RED}[$(date '+%H:%M:%S')] ERROR:${NC} $*"; }
info() { echo -e "${BLUE}[$(date '+%H:%M:%S')] INFO:${NC} $*"; }

# Check root
if [[ $EUID -ne 0 ]]; then
    error "This script must be run as root (sudo)"
    exit 1
fi

# Check backup exists
if [[ ! -d "$BACKUP_ROOT" ]]; then
    error "Backup not found at $BACKUP_ROOT"
    exit 1
fi

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     SYSTEM POWER CONFIG RESTORE - Fedora KDE                 ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Confirm
read -rp "$(echo -e "${YELLOW}This will OVERWRITE system power configs. Continue? [y/N]${NC} ")" response
[[ "$response" =~ ^[Yy]$ ]] || { log "Cancelled"; exit 0; }

# =============================================================================
# RESTORE GRUB
# =============================================================================
log "Restoring GRUB config..."

if [[ -f "$BACKUP_ROOT/grub/grub" ]]; then
    # Backup current
    cp /etc/default/grub /etc/default/grub.bak.$(date +%s)
    cp "$BACKUP_ROOT/grub/grub" /etc/default/grub
    info "  ✅ /etc/default/grub restored"

    # Regenerate grub config
    grub2-mkconfig -o /boot/grub2/grub.cfg
    info "  ✅ grub2-mkconfig completed"
else
    warn "  GRUB backup not found, skipping"
fi

# =============================================================================
# RESTORE THERMALD
# =============================================================================
log "Restoring thermald config..."

if [[ -d "$BACKUP_ROOT/thermald" ]] && [[ -n "$(ls -A "$BACKUP_ROOT/thermald")" ]]; then
    # Backup current
    [[ -d /etc/thermald ]] && cp -r /etc/thermald /etc/thermald.bak.$(date +%s)

    cp -r "$BACKUP_ROOT/thermald"/* /etc/thermald/
    info "  ✅ /etc/thermald restored"

    systemctl enable --now thermald 2>/dev/null && info "  ✅ thermald enabled & started"
else
    warn "  Thermald backup not found, skipping (Fedora default will be used)"
fi

# =============================================================================
# RESTORE TUNED
# =============================================================================
log "Restoring tuned config..."

if [[ -d "$BACKUP_ROOT/tuned" ]] && [[ -n "$(ls -A "$BACKUP_ROOT/tuned")" ]]; then
    # Backup current
    [[ -d /etc/tuned ]] && cp -r /etc/tuned /etc/tuned.bak.$(date +%s)

    cp -r "$BACKUP_ROOT/tuned"/* /etc/tuned/
    info "  ✅ /etc/tuned restored"

    # Apply saved profile
    if [[ -f "$BACKUP_ROOT/tuned/active-profile.txt" ]]; then
        PROFILE=$(grep -o 'powersave\|balanced\|throughput-performance\|latency-performance' "$BACKUP_ROOT/tuned/active-profile.txt" | head -1)
        if [[ -n "$PROFILE" ]]; then
            tuned-adm profile "$PROFILE"
            info "  ✅ tuned-adm profile $PROFILE applied"
        fi
    else
        tuned-adm profile powersave
        info "  ✅ tuned-adm profile powersave applied (default)"
    fi
else
    warn "  Tuned backup not found, skipping"
fi

# =============================================================================
# RESTORE MODPROBE.D
# =============================================================================
log "Restoring modprobe.d custom configs..."

if [[ -d "$BACKUP_ROOT/modprobe.d" ]] && [[ -n "$(ls -A "$BACKUP_ROOT/modprobe.d" 2>/dev/null | grep -v README)" ]]; then
    for file in "$BACKUP_ROOT/modprobe.d"/*.conf; do
        [[ -f "$file" ]] || continue
        cp "$file" /etc/modprobe.d/
        info "  ✅ Restored: $(basename "$file")"
    done

    # Regenerate initramfs for modprobe changes
    dracut -f
    info "  ✅ dracut -f completed (initramfs regenerated)"
else
    info "  ℹ️  No custom modprobe.d configs to restore"
fi

# =============================================================================
# INSTALL DISABLE-TURBO SERVICE
# =============================================================================
log "Installing disable-turbo systemd service..."

if [[ -f "$BACKUP_ROOT/systemd/disable-turbo.service" ]]; then
    cp "$BACKUP_ROOT/systemd/disable-turbo.service" /etc/systemd/system/
    systemctl daemon-reload
    systemctl enable --now disable-turbo.service
    info "  ✅ disable-turbo.service installed & enabled"
else
    warn "  disable-turbo.service not found in backup"
fi

# =============================================================================
# RESTORE PLYMOUTH THEME
# =============================================================================
log "Restoring Plymouth boot theme..."

PLYMOUTH_DEST="/usr/share/plymouth/themes/$PLYMOUTH_THEME_NAME"

if [[ -d "$PLYMOUTH_DEST" ]]; then
    info "  ℹ️  Plymouth theme already exists at $PLYMOUTH_DEST (skipping copy)"
elif [[ -d "$PLYMOUTH_BACKUP_ROOT/$PLYMOUTH_THEME_NAME" ]]; then
    info "  📦 Restoring Plymouth theme from shared ext4 backup..."
    mkdir -p "$(dirname "$PLYMOUTH_DEST")"
    if command -v rsync >/dev/null 2>&1; then
        rsync -a --info=progress2 "$PLYMOUTH_BACKUP_ROOT/$PLYMOUTH_THEME_NAME/" "$PLYMOUTH_DEST/"
    else
        cp -r "$PLYMOUTH_BACKUP_ROOT/$PLYMOUTH_THEME_NAME/" "$PLYMOUTH_DEST/"
    fi
    info "  ✅ Plymouth theme restored to $PLYMOUTH_DEST"
else
    warn "  ⚠️  Plymouth theme NOT found in backup locations:"
    warn "     - $PLYMOUTH_DEST (system)"
    warn "     - $PLYMOUTH_BACKUP_ROOT/$PLYMOUTH_THEME_NAME (ext4 backup)"
    warn ""
    warn "  📥 Manual install required:"
    warn "     Option 1: Download from GitHub source"
    warn "       cd /tmp && git clone https://github.com/adi1090x/huntShowdown-plymouth.git"
    warn "       sudo cp -r huntShowdown-plymouth /usr/share/plymouth/themes/"
    warn "     Option 2: Copy from another backup location"
    warn ""
    warn "  After manual install, run:"
    warn "     sudo plymouth-set-default-theme -R $PLYMOUTH_THEME_NAME"
    warn "     sudo dracut -f"
    PLYMOUTH_MANUAL=true
fi

# Apply plymouthd.conf
if [[ -f "$BACKUP_ROOT/grub/plymouthd.conf" ]]; then
    cp "$BACKUP_ROOT/grub/plymouthd.conf" /etc/plymouth/plymouthd.conf
    info "  ✅ plymouthd.conf restored"
fi

# Set theme and regenerate initramfs (only if theme exists or was restored)
if [[ -d "$PLYMOUTH_DEST" && "${PLYMOUTH_MANUAL:-false}" != "true" ]]; then
    plymouth-set-default-theme -R "$PLYMOUTH_THEME_NAME"
    dracut -f
    info "  ✅ Plymouth theme set & initramfs regenerated"
elif [[ "${PLYMOUTH_MANUAL:-false}" == "true" ]]; then
    warn "  ⏭️  Skipping plymouth-set-default-theme (manual install required first)"
fi

# =============================================================================
# DONE
# =============================================================================
echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     RESTORE COMPLETE                                           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
log "Summary of restored components:"
echo "  ✅ GRUB params (pcie_aspm, nvme, mem_sleep)"
echo "  ✅ Thermald config (cooling order, features)"
echo "  ✅ Tuned profile (powersave)"
echo "  ✅ Custom modprobe.d (if any)"
echo "  ✅ disable-turbo.service (persistent no_turbo)"
echo ""
warn "⚠️  REBOOT REQUIRED for all changes to take effect"
echo ""
read -rp "$(echo -e "${YELLOW}Reboot now? [y/N]${NC} ")" response
[[ "$response" =~ ^[Yy]$ ]] && reboot
RESTORE_EOF

    chmod +x "$BACKUP_ROOT/restore-power-config.sh"
    info "  ✅ Created: $BACKUP_ROOT/restore-power-config.sh"
}

backup_plymouth_theme() {
    log "Backing up Plymouth theme (to shared ext4 partition)..."

    local theme_name="huntShowdown-plymouth"
    local src="/usr/share/plymouth/themes/$theme_name"
    local dst="$PLYMOUTH_BACKUP_ROOT/$theme_name"

    if [[ -d "$src" ]]; then
        mkdir -p "$PLYMOUTH_BACKUP_ROOT"
        # Use rsync for efficient copy (preserves timestamps, shows progress)
        if command -v rsync >/dev/null 2>&1; then
            rsync -a --info=progress2 "$src/" "$dst/"
        else
            cp -r "$src" "$dst"
        fi
        info "  ✅ Plymouth theme: $src → $dst"
    else
        warn "  Plymouth theme not found at $src"
        info "  ℹ️  Theme can be downloaded from: https://github.com/adi1090x/huntShowdown-plymouth"
    fi

    # Also backup plymouthd.conf to power config (for restore script reference)
    if [[ -f "/etc/plymouth/plymouthd.conf" ]]; then
        cp "/etc/plymouth/plymouthd.conf" "$BACKUP_ROOT/grub/plymouthd.conf"
        info "  ✅ plymouthd.conf backed up to power config"
    fi
}

generate_metadata() {
    log "Generating metadata..."

    local meta="$BACKUP_ROOT/metadata.txt"

    {
        echo "# Power Management Config Backup Metadata"
        echo "# Generated: $(date)"
        echo "# Host: $(hostname)"
        echo "# Kernel: $(uname -r)"
        echo "# Distro: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
        echo ""
        echo "## GRUB_CMDLINE_LINUX"
        grep '^GRUB_CMDLINE_LINUX=' /etc/default/grub 2>/dev/null | cut -d'"' -f2 || echo "  (not found)"
        echo ""
        echo "## Active Tuned Profile"
        tuned-adm active 2>/dev/null || echo "  (not found)"
        echo ""
        echo "## Thermald Config Files"
        ls -1 /etc/thermald/ 2>/dev/null | sed 's/^/  /' || echo "  (not found)"
        echo ""
        echo "## Custom modprobe.d Files"
        ls -1 /etc/modprobe.d/*.conf 2>/dev/null | grep -v -E "(batman-adv|firewalld|floppy|l2tp|lockd|nvdimm|rds|tuned)\.conf" | sed 's/^/  /' || echo "  (none - only Fedora defaults)"
        echo ""
        echo "## CPU Turbo Status (current)"
        cat /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null | sed 's/^/  intel_pstate.no_turbo: /' || echo "  intel_pstate: N/A"
        cat /sys/devices/system/cpu/cpufreq/boost 2>/dev/null | sed 's/^/  cpufreq.boost: /' || echo "  cpufreq.boost: N/A"
    } > "$meta"

    info "  ✅ Metadata saved: $meta"
}

# =============================================================================
# MAIN
# =============================================================================

main() {
    log "=== Starting System Power Config Backup ==="
    log "Target: $BACKUP_ROOT"

    check_shared_partition

    backup_grub
    backup_thermald
    backup_tuned
    backup_modprobe
    backup_plymouth_theme
    create_disable_turbo_service
    create_restore_script
    generate_metadata

    log "=== Backup Complete ==="
    log "Files saved to: $BACKUP_ROOT"
    echo ""
    info "Backup Summary:"
    du -sh "$BACKUP_ROOT"/* 2>/dev/null | sort -h
    echo ""
    info "Log saved to: $LOG_FILE"
    echo ""
    info "Next steps after fresh Fedora install:"
    info "  1. Ensure linux partition (nvme0n1p9) is mounted at /run/media/r4mzy/linux/"
    info "     (usually auto-mounts via /etc/fstab or GNOME/KDE automount)"
    info "  2. Run restore: sudo $BACKUP_ROOT/restore-power-config.sh"
    info "  3. Reboot"
}

# Run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main
fi