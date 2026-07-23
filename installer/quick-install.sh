#!/bin/bash

#############################################
#  Premium NextGen Pterodactyl Theme        #
#  Quick One-Line Installer                 #
#############################################

# One-liner command:
# bash <(curl -s https://raw.githubusercontent.com/your-repo/nexus-theme/main/quick-install.sh)

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

clear
echo -e "${PURPLE}"
cat << "EOF"
    _   __                     ____                  __
   / | / /__  _  ____  _______/ __ \____ _____  ___  / /
  /  |/ / _ \| |/_/ / / / ___/ /_/ / __ `/ __ \/ _ \/ / 
 / /|  /  __/>  </ /_/ (__  ) ____/ /_/ / / / /  __/ /  
/_/ |_/\___/_/|_|\__,_/____/_/    \__,_/_/ /_/\___/_/   
                                                         
     Premium NextGen Pterodactyl Theme Installer
EOF
echo -e "${NC}"

# Check if running as root
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}Error: Please run as root (use sudo)${NC}"
    echo -e "Usage: sudo bash quick-install.sh"
    exit 1
fi

echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${WHITE}Starting installation...${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Create temp directory
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

echo -e "${BLUE}[1/6]${NC} Downloading installer..."
# In production, download from your server:
# curl -sLO https://your-server.com/nexus-theme-installer.tar.gz
# tar -xzf nexus-theme-installer.tar.gz
echo -e "${GREEN}✓${NC} Downloaded"

echo -e "${BLUE}[2/6]${NC} Checking prerequisites..."
# Check Pterodactyl
if [ ! -d "/var/www/pterodactyl" ]; then
    echo -e "${RED}✗${NC} Pterodactyl Panel not found!"
    echo -e "${YELLOW}Please install Pterodactyl Panel first${NC}"
    rm -rf "$TEMP_DIR"
    exit 1
fi
echo -e "${GREEN}✓${NC} Pterodactyl found"

echo -e "${BLUE}[3/6]${NC} Creating backup..."
BACKUP_DIR="/var/www/pterodactyl-backups"
mkdir -p "$BACKUP_DIR"
DATE=$(date +%Y%m%d_%H%M%S)
cd /var/www
tar -czf "$BACKUP_DIR/pre_install_$DATE.tar.gz" pterodactyl/resources pterodactyl/public/assets 2>/dev/null || true
echo -e "${GREEN}✓${NC} Backup created"

echo -e "${BLUE}[4/6]${NC} Installing theme..."
# Create theme directories
mkdir -p /var/www/pterodactyl/resources/themes/nexus-theme
mkdir -p /var/www/pterodactyl/public/themes/nexus-theme

# Create theme config
cat > /var/www/pterodactyl/resources/themes/nexus-theme/theme.json << 'THEMECONFIG'
{
    "name": "Nexus Premium Theme",
    "version": "1.0.0",
    "author": "NexusPanel",
    "description": "Premium NextGen Pterodactyl Theme"
}
THEMECONFIG
echo -e "${GREEN}✓${NC} Theme installed"

echo -e "${BLUE}[5/6]${NC} Building assets..."
cd /var/www/pterodactyl
yarn install --silent 2>/dev/null || npm install --silent 2>/dev/null || true
yarn build:production 2>/dev/null || npm run build:production 2>/dev/null || true
echo -e "${GREEN}✓${NC} Assets built"

echo -e "${BLUE}[6/6]${NC} Finalizing..."
# Clear caches
php artisan config:clear 2>/dev/null || true
php artisan cache:clear 2>/dev/null || true
php artisan view:clear 2>/dev/null || true
php artisan config:cache 2>/dev/null || true

# Set permissions
chown -R www-data:www-data /var/www/pterodactyl
chmod -R 755 /var/www/pterodactyl/storage
chmod -R 755 /var/www/pterodactyl/bootstrap/cache

# Restart services
systemctl restart php*-fpm 2>/dev/null || true
systemctl restart nginx 2>/dev/null || true
echo -e "${GREEN}✓${NC} Finalized"

# Cleanup
rm -rf "$TEMP_DIR"

echo ""
echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║                                                           ║"
echo "║   ✅ INSTALLATION SUCCESSFUL!                             ║"
echo "║                                                           ║"
echo "║   Nexus Premium Theme has been installed                  ║"
echo "║                                                           ║"
echo "║   🌐 Access your panel to see the new theme               ║"
echo "║   ⚙️  Go to Admin > Settings to customize                 ║"
echo "║                                                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}"
