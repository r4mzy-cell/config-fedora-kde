#!/usr/bin/env bash
# =============================================================================
# Master Restore Script: Guides through complete restore (Power + KDE)
# Note: Power restore requires sudo and reboot, so this script orchestrates the process
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
POWER_RESTORE="/run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh"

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

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     MASTER RESTORE: System Power + KDE Plasma Config         ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
warn "⚠️  THIS SCRIPT ORCHESTRATES A MULTI-STEP PROCESS REQUIRING REBOOT"
warn "⚠️  RUN THIS AFTER FRESH FEDORA KDE INSTALL"
echo ""

# Step 1: Check linux partition (nvme0n1p9)
info "Step 1: Checking linux partition (nvme0n1p9)..."
if [[ ! -d "/run/media/r4mzy/linux" ]]; then
    warn "linux partition not mounted at /run/media/r4mzy/linux"
    warn "This partition (nvme0n1p9) should auto-mount on Fedora KDE"
    read -rp "$(echo -e "${YELLOW}Try to mount? [y/N]${NC} ")" response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        sudo mount /dev/nvme0n1p9 /run/media/r4mzy/linux
        info "✅ linux partition mounted"
    else
        error "Cannot proceed without linux partition"
        exit 1
    fi
else
    info "✅ linux partition already mounted at /run/media/r4mzy/linux"
fi

# Step 2: Check power backup exists
if [[ ! -f "$POWER_RESTORE" ]]; then
    error "Power restore script not found: $POWER_RESTORE"
    error "Run ./backup-power-config.sh on the source system first"
    exit 1
fi
info "✅ Power restore script found"

# Step 3: Run power restore (requires sudo)
echo ""
info "Step 2: Restoring SYSTEM POWER CONFIG (requires sudo)..."
warn "This will modify: /etc/default/grub, /etc/thermald/, /etc/tuned/, /etc/modprobe.d/, systemd, Plymouth"
warn "A REBOOT IS REQUIRED AFTER THIS STEP"
read -rp "$(echo -e "${YELLOW}Run power restore now? [y/N]${NC} ")" response
if [[ "$response" =~ ^[Yy]$ ]]; then
    sudo "$POWER_RESTORE"
    # If we reach here, user chose not to reboot in the power restore script
    warn "⚠️  Power restore completed. REBOOT IS REQUIRED before KDE restore."
    read -rp "$(echo -e "${YELLOW}Reboot now? [y/N]${NC} ")" response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        sudo reboot
    else
        warn "You MUST reboot before running KDE restore. Exiting."
        exit 0
    fi
else
    warn "Skipping power restore. You can run it later with:"
    warn "  sudo $POWER_RESTORE"
fi

# Step 4: KDE Restore (after reboot)
echo ""
info "Step 3: Restoring KDE PLASMA CONFIG (user level)..."
warn "Run this AFTER reboot from power restore"
read -rp "$(echo -e "${YELLOW}Run KDE restore now? [y/N]${NC} ")" response
if [[ "$response" =~ ^[Yy]$ ]]; then
    if [[ -f "$SCRIPT_DIR/restore-kde.sh" ]]; then
        "$SCRIPT_DIR/restore-kde.sh"
    else
        error "restore-kde.sh not found!"
        exit 1
    fi
else
    info "Skipping KDE restore. Run manually later with:"
    info "  $SCRIPT_DIR/restore-kde.sh"
fi

# Step 5: Plymouth (manual, sudo)
echo ""
info "Step 4: Plymouth Boot Theme (manual, requires sudo)..."
echo "Run after KDE restore:"
echo "  sudo cp -r $SCRIPT_DIR/kde-backup/config/plymouth/themes/huntShowdown-plymouth /usr/share/plymouth/themes/"
echo "  sudo cp $SCRIPT_DIR/kde-backup/config/plymouth/plymouthd.conf /etc/plymouth/plymouthd.conf"
echo "  sudo plymouth-set-default-theme -R huntShowdown-plymouth"
echo "  sudo dracut -f"

echo ""
log "╔══════════════════════════════════════════════════════════════╗"
log "║     MASTER RESTORE GUIDE COMPLETE                             ║"
log "╚══════════════════════════════════════════════════════════════╝"