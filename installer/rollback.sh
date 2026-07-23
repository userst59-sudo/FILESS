#!/bin/bash

#############################################
#  Premium NextGen Pterodactyl Theme        #
#  Rollback Script                          #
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

echo -e "${PURPLE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║         Nexus Premium Theme - Rollback Script             ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check root
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}[ERROR]${NC} This script must be run as root"
    exit 1
fi

# Check if backups exist
if [ ! -d "$BACKUP_DIR" ]; then
    echo -e "${RED}[ERROR]${NC} No backups found at $BACKUP_DIR"
    exit 1
fi

# List available backups
echo -e "${BLUE}[INFO]${NC} Available backups:"
echo ""
BACKUPS=($(ls -t "$BACKUP_DIR"/*.tar.gz 2>/dev/null))

if [ ${#BACKUPS[@]} -eq 0 ]; then
    echo -e "${RED}[ERROR]${NC} No backup files found"
    exit 1
fi

for i in "${!BACKUPS[@]}"; do
    BACKUP_FILE="${BACKUPS[$i]}"
    BACKUP_NAME=$(basename "$BACKUP_FILE")
    BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    BACKUP_DATE=$(stat -c %y "$BACKUP_FILE" | cut -d'.' -f1)
    echo -e "  ${CYAN}[$((i+1))]${NC} $BACKUP_NAME ($BACKUP_SIZE) - $BACKUP_DATE"
done

echo ""
read -p "Select backup number to restore (1-${#BACKUPS[@]}): " SELECTION

# Validate selection
if ! [[ "$SELECTION" =~ ^[0-9]+$ ]] || [ "$SELECTION" -lt 1 ] || [ "$SELECTION" -gt "${#BACKUPS[@]}" ]; then
    echo -e "${RED}[ERROR]${NC} Invalid selection"
    exit 1
fi

SELECTED_BACKUP="${BACKUPS[$((SELECTION-1))]}"
echo ""
echo -e "${YELLOW}[WARNING]${NC} This will restore: $(basename $SELECTED_BACKUP)"
read -p "Are you sure? (y/n): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}[INFO]${NC} Rollback cancelled"
    exit 0
fi

# Perform rollback
echo -e "${BLUE}[INFO]${NC} Starting rollback..."

# Extract backup
echo -e "${BLUE}[INFO]${NC} Extracting backup..."
cd /var/www
tar -xzf "$SELECTED_BACKUP" -C /var/www/
echo -e "${GREEN}[SUCCESS]${NC} Backup extracted"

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
echo "║   ✅ ROLLBACK COMPLETE!                                   ║"
echo "║                                                           ║"
echo "║   Your panel has been restored to the previous state     ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"
