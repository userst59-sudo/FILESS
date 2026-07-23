# 🚀 Nexus Premium Theme - Installation Guide

## Premium NextGen Pterodactyl Panel Theme

---

## ⚡ Quick Install (One Command)

SSH into your VPS and run:

```bash
cd /tmp && curl -sLO https://your-server.com/nexus-install.sh && sudo bash nexus-install.sh
```

Or if you have the files locally:

```bash
cd /path/to/installer && sudo bash install.sh
```

---

## 📋 Requirements

| Requirement | Version |
|------------|---------|
| Pterodactyl Panel | 1.11.x or later |
| PHP | 8.1+ |
| Node.js | 18 LTS or later |
| Yarn/NPM | Latest |
| Composer | 2.x |

---

## 📦 Manual Installation

### Step 1: SSH into your server
```bash
ssh root@your-server-ip
```

### Step 2: Navigate to temp directory
```bash
cd /tmp
```

### Step 3: Download the installer
```bash
wget https://your-server.com/nexus-theme.tar.gz
tar -xzf nexus-theme.tar.gz
cd nexus-theme-installer
```

### Step 4: Run the installer
```bash
chmod +x install.sh
sudo bash install.sh
```

### Step 5: Follow the prompts
The installer will:
- ✅ Check prerequisites
- ✅ Create automatic backup
- ✅ Install theme files
- ✅ Build assets
- ✅ Clear caches
- ✅ Set permissions
- ✅ Restart services

---

## 🔧 Available Commands

### Install Theme
```bash
sudo bash install.sh
```

### Update Theme
```bash
sudo bash update.sh
```

### Rollback to Previous Version
```bash
sudo bash rollback.sh
```

### Uninstall Theme
```bash
sudo bash uninstall.sh
```

---

## 📁 File Locations

| Description | Path |
|-------------|------|
| Theme Files | `/var/www/pterodactyl/resources/themes/nexus-theme/` |
| Public Assets | `/var/www/pterodactyl/public/themes/nexus-theme/` |
| Backups | `/var/www/pterodactyl-backups/` |
| Install Log | `/var/www/pterodactyl/resources/themes/nexus-theme/.installed` |

---

## 🎨 Customization

After installation:

1. Login to your Pterodactyl Panel
2. Go to **Admin Area**
3. Navigate to **Settings** → **Theme**
4. Select **Nexus Premium Theme**
5. Customize colors, logo, and settings

### Available Options:
- 🎨 Primary & Accent Colors
- 🌙 Dark/Light/Auto Mode
- ✨ Animations Toggle
- 🔮 Glass Effects
- 📱 Compact Mode
- 🖼️ Custom Logo & Favicon
- 📝 Footer Text
- 🔗 Social Links
- 📢 Announcement Banner

---

## 🆘 Troubleshooting

### Theme not showing?
```bash
cd /var/www/pterodactyl
php artisan cache:clear
php artisan view:clear
php artisan config:clear
```

### Permission issues?
```bash
sudo chown -R www-data:www-data /var/www/pterodactyl
sudo chmod -R 755 /var/www/pterodactyl/storage
```

### Assets not loading?
```bash
cd /var/www/pterodactyl
yarn install
yarn build:production
```

### Services not responding?
```bash
sudo systemctl restart nginx
sudo systemctl restart php8.2-fpm
```

---

## 📞 Support

- 📧 Email: support@nexuspanel.io
- 💬 Discord: discord.gg/nexuspanel
- 📚 Docs: docs.nexuspanel.io

---

## 📜 License

This theme is licensed for single-domain use. Redistribution is prohibited.

© 2026 NexusPanel. All rights reserved.
