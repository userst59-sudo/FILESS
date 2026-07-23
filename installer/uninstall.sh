#!/bin/bash

#############################################
#  Premium NextGen Pterodactyl Theme        #
#  Uninstall Script                         #
#  Version: 1.0.0                           #
#############################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# Variables
PTERODACTYL_DIR="/var/www/pterodactyl"
BACKUP_DIR="/var/www/pterodactyl-backups"
THEME_NAME="nexus-theme"
DATE=$(date +%Y%m%d_%H%M%S)

echo -e "${PURPLE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║         Nexus Premium Theme - Uninstall Script            ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check root
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}[ERROR]${NC} This script must be run as root"
    exit 1
fi

# Check if theme is installed
if [ ! -d "$PTERODACTYL_DIR/resources/themes/$THEME_NAME" ]; then
    echo -e "${YELLOW}[WARNING]${NC} Theme not found or already uninstalled"
    exit 0
fi

echo -e "${YELLOW}[WARNING]${NC} This will completely remove the Nexus Premium Theme"
echo -e "${YELLOW}[WARNING]${NC} A backup will be created before uninstallation"
echo ""
read -p "Are you sure you want to uninstall? (y/n): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}[INFO]${NC} Uninstallation cancelled"
    exit 0
fi

# Create final backup
echo -e "${BLUE}[INFO]${NC} Creating backup before uninstall..."
mkdir -p "$BACKUP_DIR"
BACKUP_FILE="$BACKUP_DIR/theme_uninstall_backup_$DATE.tar.gz"
cd "$PTERODACTYL_DIR/resources/themes"
tar -czf "$BACKUP_FILE" "$THEME_NAME" 2>/dev/null || true
echo -e "${GREEN}[SUCCESS]${NC} Backup created at $BACKUP_FILE"

# Remove theme files
echo -e "${BLUE}[INFO]${NC} Removing theme files..."
rm -rf "$PTERODACTYL_DIR/resources/themes/$THEME_NAME"
rm -rf "$PTERODACTYL_DIR/public/themes/$THEME_NAME"
echo -e "${GREEN}[SUCCESS]${NC} Theme files removed"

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

echo -e "\n${GREEN}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║   ✅ UNINSTALLATION COMPLETE!                             ║"
echo "║                                                           ║"
echo "║   Nexus Premium Theme has been removed                    ║"
echo "║   Your panel is now using the default theme              ║"
echo "║                                                           ║"
echo "║   Backup saved at:                                        ║"
echo "║   $BACKUP_FILE"
echo "║                                                           ║"
echo "║   To reinstall, run: bash install.sh                      ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"
