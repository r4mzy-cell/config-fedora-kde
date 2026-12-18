#!/usr/bin/env bash
# =============================================================================
# Commit KDE Plasma Backup to Git Repository
# =============================================================================

set -euo pipefail

REPO_DIR="/run/media/r4mzy/linux/opencode-linux-project/config-fedora"
BACKUP_DIR="$REPO_DIR/kde-backup"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${GREEN}[$(date '+%H:%M:%S')]${NC} $*"; }
warn() { echo -e "${YELLOW}[$(date '+%H:%M:%S')] WARNING:${NC} $*"; }
info() { echo -e "${BLUE}[$(date '+%H:%M:%S')] INFO:${NC} $*"; }

cd "$REPO_DIR"

# Initialize git if needed
if [[ ! -d ".git" ]]; then
    log "Initializing git repository..."
    git init
    git branch -m main
fi

# Create .gitignore
cat > .gitignore << 'EOF'
# Backup logs
kde-backup/logs/

# Temporary files
*.tmp
*.swp
*~

# Sensitive - never commit certificates/keys
kde-backup/local-share/kdeconnect/*.pem
kde-backup/config/kdeconnect/*.pem

# Large media files (wallpapers, videos)
kde-backup/local-share/wallpapers/*.mp4
kde-backup/local-share/wallpapers/*.webm
kde-backup/local-share/plasma/wallpapers/*.mp4
kde-backup/local-share/plasma/wallpapers/*.webm

# Large theme/icon binary assets (reinstall from store.kde.org or GitHub)
kde-backup/local-share/plasma/look-and-feel/
kde-backup/local-share/plasma/desktoptheme/
kde-backup/local-share/icons/
kde-backup/local-share/aurorae/themes/
kde-backup/local-share/sddm/themes/
kde-backup/local-share/wallpapers/

# Cache
kde-backup/local-share/plasma/*/cache/
kde-backup/config/*/cache/

# Video wallpaper source files (large)
kde-backup/local-share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn/
EOF

# Add all backup files
log "Adding backup files to git..."
git add kde-backup/

# Check if there are changes
if git diff --cached --quiet; then
    warn "No changes to commit"
    exit 0
fi

# Generate commit message with summary
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
HOST=$(hostname)
PLASMA_VER=$(plasmashell --version 2>/dev/null | head -1 | cut -d' ' -f2 || echo "unknown")

# Count files
CONFIG_FILES=$(find "$BACKUP_DIR/config" -type f 2>/dev/null | wc -l)
LOCAL_FILES=$(find "$BACKUP_DIR/local-share" -type f 2>/dev/null | wc -l)
TOTAL_SIZE=$(du -sh "$BACKUP_DIR" 2>/dev/null | cut -f1)

COMMIT_MSG="chore(kde): backup Plasma config - $TIMESTAMP

Host: $HOST
Plasma: $PLASMA_VER
Config files: $CONFIG_FILES
Local share files: $LOCAL_FILES
Total size: $TOTAL_SIZE

Includes:
- Panel layout & widgets (plasma-org.kde.plasma.desktop-appletsrc)
- KWin effects, rules, output config
- Global shortcuts (kglobalshortcutsrc)
- Color schemes, icons, Aurorae themes
- Custom plasmoids (Modern Clock, KDE Control Station, Andromeda Launcher, Panel Colorizer)
- Video wallpaper (Smart Video Wallpaper Reborn)
- GTK/Qt theming (Breeze, Win11-black-dark icons)
- Systemd user services
- Autostart applications
- Shell config (.bashrc, .bashrc.d)
- SDDM theme, lockscreen wallpaper"

log "Committing..."
git commit -m "$COMMIT_MSG"

log "Commit complete!"
info "To push to GitHub:"
echo "  git remote add origin https://github.com/YOUR_USERNAME/config-fedora-kde.git"
echo "  git push -u origin main"

# Show recent commits
echo ""
info "Recent commits:"
git log --oneline -5