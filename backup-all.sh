#!/usr/bin/env bash
# =============================================================================
# Master Backup Script: Runs both KDE config backup and System Power config backup
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     MASTER BACKUP: KDE + System Power Config                 ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# 1. KDE Config Backup (user level)
echo "📦 [1/2] Running KDE Plasma config backup..."
echo "────────────────────────────────────────────────────────────"
if [[ -f "$SCRIPT_DIR/backup-kde.sh" ]]; then
    "$SCRIPT_DIR/backup-kde.sh"
else
    echo "❌ backup-kde.sh not found!"
    exit 1
fi

echo ""
echo "────────────────────────────────────────────────────────────"

# 2. System Power Config Backup (system level)
echo "📦 [2/2] Running System Power config backup..."
echo "────────────────────────────────────────────────────────────"
if [[ -f "$SCRIPT_DIR/backup-power-config.sh" ]]; then
    "$SCRIPT_DIR/backup-power-config.sh"
else
    echo "❌ backup-power-config.sh not found!"
    exit 1
fi

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     MASTER BACKUP COMPLETE                                    ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "📋 Summary:"
echo "  ✅ KDE Plasma config → $SCRIPT_DIR/kde-backup/ (git-tracked)"
echo "  ✅ System Power config → /run/media/r4mzy/linux/my-config-backup/power/ (shared ext4, nvme0n1p9)"
echo ""
echo "📋 Next steps after fresh Fedora install:"
echo "  1. Ensure linux partition (nvme0n1p9) mounted at /run/media/r4mzy/linux/"
echo "  2. Restore POWER (sudo): /run/media/r4mzy/linux/my-config-backup/power/restore-power-config.sh"
echo "  3. REBOOT"
echo "  4. Restore KDE: ./restore-kde.sh"
echo "  5. Logout/login or reboot"