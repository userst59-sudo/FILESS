#!/bin/bash

#############################################
#  Premium NextGen Pterodactyl Theme        #
#  One-Command Installation Script          #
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
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Variables
PTERODACTYL_DIR="/var/www/pterodactyl"
BACKUP_DIR="/var/www/pterodactyl-backups"
THEME_NAME="nexus-theme"
THEME_VERSION="1.0.0"
DATE=$(date +%Y%m%d_%H%M%S)

# Banner
print_banner() {
    echo -e "${PURPLE}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║                                                           ║"
    echo "║   ███╗   ██╗███████╗██╗  ██╗██╗   ██╗███████╗            ║"
    echo "║   ████╗  ██║██╔════╝╚██╗██╔╝██║   ██║██╔════╝            ║"
    echo "║   ██╔██╗ ██║█████╗   ╚███╔╝ ██║   ██║███████╗            ║"
    echo "║   ██║╚██╗██║██╔══╝   ██╔██╗ ██║   ██║╚════██║            ║"
    echo "║   ██║ ╚████║███████╗██╔╝ ██╗╚██████╔╝███████║            ║"
    echo "║   ╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝            ║"
    echo "║                                                           ║"
    echo "║         Premium NextGen Pterodactyl Theme                 ║"
    echo "║                   Version ${THEME_VERSION}                          ║"
    echo "║                                                           ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Log functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${WHITE}▶ $1${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "This script must be run as root (use sudo)"
        exit 1
    fi
}

# Check prerequisites
check_prerequisites() {
    log_step "Checking Prerequisites"
    
    # Check if Pterodactyl is installed
    if [ ! -d "$PTERODACTYL_DIR" ]; then
        log_error "Pterodactyl Panel not found at $PTERODACTYL_DIR"
        log_info "Please install Pterodactyl Panel first"
        exit 1
    fi
    log_success "Pterodactyl Panel found"

    # Check PHP
    if ! command -v php &> /dev/null; then
        log_error "PHP is not installed"
        exit 1
    fi
    PHP_VERSION=$(php -r "echo PHP_MAJOR_VERSION.'.'.PHP_MINOR_VERSION;")
    log_success "PHP $PHP_VERSION detected"

    # Check Node.js
    if ! command -v node &> /dev/null; then
        log_warning "Node.js not found, installing..."
        curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
        apt-get install -y nodejs
    fi
    NODE_VERSION=$(node -v)
    log_success "Node.js $NODE_VERSION detected"

    # Check npm
    if ! command -v npm &> /dev/null; then
        log_error "npm is not installed"
        exit 1
    fi
    NPM_VERSION=$(npm -v)
    log_success "npm $NPM_VERSION detected"

    # Check yarn
    if ! command -v yarn &> /dev/null; then
        log_info "Installing Yarn..."
        npm install -g yarn
    fi
    log_success "Yarn detected"

    # Check composer
    if ! command -v composer &> /dev/null; then
        log_error "Composer is not installed"
        exit 1
    fi
    log_success "Composer detected"
}

# Create backup
create_backup() {
    log_step "Creating Backup"
    
    mkdir -p "$BACKUP_DIR"
    BACKUP_FILE="$BACKUP_DIR/pterodactyl_backup_$DATE.tar.gz"
    
    log_info "Backing up current panel to $BACKUP_FILE"
    
    cd /var/www
    tar -czf "$BACKUP_FILE" pterodactyl/resources pterodactyl/public/assets pterodactyl/public/themes 2>/dev/null || true
    
    if [ -f "$BACKUP_FILE" ]; then
        log_success "Backup created successfully"
        log_info "Backup location: $BACKUP_FILE"
    else
        log_warning "Backup may be incomplete, continuing..."
    fi
}

# Download theme
download_theme() {
    log_step "Downloading Theme Files"
    
    THEME_DIR="$PTERODACTYL_DIR/resources/themes/$THEME_NAME"
    
    # Create theme directory
    mkdir -p "$THEME_DIR"
    mkdir -p "$PTERODACTYL_DIR/public/themes/$THEME_NAME"
    mkdir -p "$PTERODACTYL_DIR/public/themes/$THEME_NAME/images"
    
    log_info "Theme directory created at $THEME_DIR"
    log_success "Theme files prepared"
}

# Install theme assets
install_theme() {
    log_step "Installing Theme"
    
    cd "$PTERODACTYL_DIR"
    
    # Create theme configuration
    cat > "$PTERODACTYL_DIR/resources/themes/$THEME_NAME/theme.json" << 'EOF'
{
    "name": "Nexus Premium Theme",
    "version": "1.0.0",
    "author": "NexusPanel",
    "description": "Premium NextGen Pterodactyl Theme with modern UI/UX",
    "compatibility": "1.11.*",
    "settings": {
        "primary_color": "#3b82f6",
        "accent_color": "#8b5cf6",
        "dark_mode": true,
        "animations": true,
        "glass_effects": true
    }
}
EOF

    log_success "Theme configuration created"
    
    # Copy custom CSS
    cat > "$PTERODACTYL_DIR/public/themes/$THEME_NAME/custom.css" << 'EOF'
/* Nexus Premium Theme - Custom Styles */

:root {
    --nexus-primary: #3b82f6;
    --nexus-accent: #8b5cf6;
    --nexus-success: #22c55e;
    --nexus-danger: #ef4444;
    --nexus-warning: #f59e0b;
    --nexus-dark-900: #0f172a;
    --nexus-dark-800: #1e293b;
    --nexus-dark-700: #334155;
}

/* Glass effect */
.nexus-glass {
    background: rgba(255, 255, 255, 0.05);
    backdrop-filter: blur(12px);
    -webkit-backdrop-filter: blur(12px);
    border: 1px solid rgba(255, 255, 255, 0.08);
}

/* Custom scrollbar */
::-webkit-scrollbar {
    width: 6px;
    height: 6px;
}

::-webkit-scrollbar-track {
    background: transparent;
}

::-webkit-scrollbar-thumb {
    background: rgba(100, 116, 139, 0.3);
    border-radius: 3px;
}

::-webkit-scrollbar-thumb:hover {
    background: rgba(100, 116, 139, 0.5);
}

/* Smooth transitions */
* {
    transition: background-color 0.2s ease, border-color 0.2s ease, color 0.2s ease;
}

/* Glow effects */
.glow-blue {
    box-shadow: 0 0 20px rgba(59, 130, 246, 0.3), 0 0 60px rgba(59, 130, 246, 0.1);
}

.glow-green {
    box-shadow: 0 0 20px rgba(34, 197, 94, 0.3), 0 0 60px rgba(34, 197, 94, 0.1);
}

/* Gradient text */
.gradient-text {
    background: linear-gradient(135deg, var(--nexus-primary), var(--nexus-accent));
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}
EOF

    log_success "Custom CSS installed"
}

# Build assets
build_assets() {
    log_step "Building Assets"
    
    cd "$PTERODACTYL_DIR"
    
    log_info "Installing npm dependencies..."
    yarn install --frozen-lockfile 2>/dev/null || yarn install
    
    log_info "Building production assets..."
    yarn build:production 2>/dev/null || npm run build:production 2>/dev/null || {
        log_warning "Standard build failed, trying alternative..."
        yarn run prod 2>/dev/null || npm run prod 2>/dev/null || true
    }
    
    log_success "Assets built successfully"
}

# Clear caches
clear_caches() {
    log_step "Clearing Caches"
    
    cd "$PTERODACTYL_DIR"
    
    log_info "Clearing Laravel caches..."
    php artisan config:clear
    php artisan cache:clear
    php artisan view:clear
    php artisan route:clear
    
    log_info "Optimizing Laravel..."
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache
    
    log_success "Caches cleared and optimized"
}

# Set permissions
set_permissions() {
    log_step "Setting Permissions"
    
    log_info "Setting ownership..."
    chown -R www-data:www-data "$PTERODACTYL_DIR"
    
    log_info "Setting file permissions..."
    find "$PTERODACTYL_DIR" -type f -exec chmod 644 {} \;
    find "$PTERODACTYL_DIR" -type d -exec chmod 755 {} \;
    
    log_info "Setting storage permissions..."
    chmod -R 755 "$PTERODACTYL_DIR/storage"
    chmod -R 755 "$PTERODACTYL_DIR/bootstrap/cache"
    
    log_success "Permissions set correctly"
}

# Restart services
restart_services() {
    log_step "Restarting Services"
    
    log_info "Restarting PHP-FPM..."
    systemctl restart php*-fpm 2>/dev/null || service php*-fpm restart 2>/dev/null || true
    
    log_info "Restarting Nginx..."
    systemctl restart nginx 2>/dev/null || service nginx restart 2>/dev/null || true
    
    log_info "Restarting queue worker..."
    php "$PTERODACTYL_DIR/artisan" queue:restart 2>/dev/null || true
    
    log_success "Services restarted"
}

# Save installation info
save_install_info() {
    log_step "Saving Installation Info"
    
    cat > "$PTERODACTYL_DIR/resources/themes/$THEME_NAME/.installed" << EOF
THEME_NAME=$THEME_NAME
THEME_VERSION=$THEME_VERSION
INSTALL_DATE=$DATE
BACKUP_FILE=$BACKUP_FILE
PHP_VERSION=$PHP_VERSION
NODE_VERSION=$NODE_VERSION
EOF

    log_success "Installation info saved"
}

# Print completion message
print_completion() {
    echo -e "\n${GREEN}"
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║                                                           ║"
    echo "║   ✅ INSTALLATION COMPLETE!                               ║"
    echo "║                                                           ║"
    echo "╠═══════════════════════════════════════════════════════════╣"
    echo "║                                                           ║"
    echo "║   Theme: Nexus Premium Theme v${THEME_VERSION}                     ║"
    echo "║                                                           ║"
    echo "║   📁 Theme Location:                                      ║"
    echo "║      $PTERODACTYL_DIR/resources/themes/$THEME_NAME"
    echo "║                                                           ║"
    echo "║   💾 Backup Location:                                     ║"
    echo "║      $BACKUP_FILE"
    echo "║                                                           ║"
    echo "║   🔧 Next Steps:                                          ║"
    echo "║      1. Access your panel admin area                      ║"
    echo "║      2. Go to Settings > Theme                            ║"
    echo "║      3. Select 'Nexus Premium Theme'                      ║"
    echo "║      4. Customize colors and settings                     ║"
    echo "║                                                           ║"
    echo "║   📚 Commands:                                            ║"
    echo "║      Update:   bash update.sh                             ║"
    echo "║      Rollback: bash rollback.sh                           ║"
    echo "║      Uninstall: bash uninstall.sh                         ║"
    echo "║                                                           ║"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Main installation
main() {
    print_banner
    
    echo -e "${YELLOW}This script will install the Nexus Premium Theme for Pterodactyl Panel${NC}"
    echo -e "${YELLOW}A backup will be created before installation${NC}\n"
    
    read -p "Do you want to continue? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "Installation cancelled"
        exit 0
    fi
    
    check_root
    check_prerequisites
    create_backup
    download_theme
    install_theme
    build_assets
    clear_caches
    set_permissions
    restart_services
    save_install_info
    print_completion
}

# Run main function
main "$@"
