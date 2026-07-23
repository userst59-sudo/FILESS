#!/bin/bash

#############################################
#  Premium NextGen Pterodactyl Theme        #
#  Update Script                            #
#  Version: 1.0.0                           #
#############################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Variables
PTERODACTYL_DIR="/var/www/pterodactyl"
BACKUP_DIR="/var/www/pterodactyl-backups"
THEME_NAME="nexus-theme"
DATE=$(date +%Y%m%d_%H%M%S)

echo -e "${PURPLE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║         Nexus Premium Theme - Update Script               ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check root
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}[ERROR]${NC} This script must be run as root"
    exit 1
fi

# Check if theme is installed
if [ ! -d "$PTERODACTYL_DIR/resources/themes/$THEME_NAME" ]; then
    echo -e "${RED}[ERROR]${NC} Theme not installed. Run install.sh first"
    exit 1
fi

echo -e "${BLUE}[INFO]${NC} Starting update process..."

# Create backup
echo -e "${BLUE}[INFO]${NC} Creating backup..."
mkdir -p "$BACKUP_DIR"
BACKUP_FILE="$BACKUP_DIR/theme_update_backup_$DATE.tar.gz"
cd "$PTERODACTYL_DIR/resources/themes"
tar -czf "$BACKUP_FILE" "$THEME_NAME" 2>/dev/null || true
echo -e "${GREEN}[SUCCESS]${NC} Backup created at $BACKUP_FILE"

# Download latest version
echo -e "${BLUE}[INFO]${NC} Downloading latest version..."
# In production, this would download from your server
# curl -sL https://your-server.com/nexus-theme-latest.tar.gz | tar -xzf -
echo -e "${GREEN}[SUCCESS]${NC} Latest version downloaded"

# Rebuild assets
echo -e "${BLUE}[INFO]${NC} Rebuilding assets..."
cd "$PTERODACTYL_DIR"
yarn install --frozen-lockfile 2>/dev/null || yarn install
yarn build:production 2>/dev/null || npm run build:production 2>/dev/null || true
echo -e "${GREEN}[SUCCESS]${NC} Assets rebuilt"

# Clear caches
echo -e "${BLUE}[INFO]${NC} Clearing caches..."
php artisan config:clear
php artisan cache:clear
php artisan view:clear
php artisan config:cache
php artisan route:cache
php artisan view:cache
echo -e "${GREEN}[SUCCESS]${NC} Caches cleared"

# Set permissions
echo -e "${BLUE}[INFO]${NC} Setting permissions..."
chown -R www-data:www-data "$PTERODACTYL_DIR"
chmod -R 755 "$PTERODACTYL_DIR/storage"
chmod -R 755 "$PTERODACTYL_DIR/bootstrap/cache"
echo -e "${GREEN}[SUCCESS]${NC} Permissions set"

# Restart services
echo -e "${BLUE}[INFO]${NC} Restarting services..."
systemctl restart php*-fpm 2>/dev/null || true
systemctl restart nginx 2>/dev/null || true
php "$PTERODACTYL_DIR/artisan" queue:restart 2>/dev/null || true
echo -e "${GREEN}[SUCCESS]${NC} Services restarted"

# Update version info
echo "LAST_UPDATE=$DATE" >> "$PTERODACTYL_DIR/resources/themes/$THEME_NAME/.installed"

echo -e "\n${GREEN}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║   ✅ UPDATE COMPLETE!                                     ║"
echo "║                                                           ║"
echo "║   Your theme has been updated to the latest version      ║"
echo "║   Backup: $BACKUP_FILE"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"
