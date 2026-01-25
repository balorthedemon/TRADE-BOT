#!/bin/bash
#
# DigitalOcean Droplet Setup Script for TRADE-BOT
# Run this script on a fresh Ubuntu 22.04 droplet
#
# Usage: curl -sSL https://raw.githubusercontent.com/balorthedemon/TRADE-BOT/main/setup-droplet.sh | bash
#

set -e

echo "=================================================="
echo "TRADE-BOT DigitalOcean Droplet Setup"
echo "=================================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (use sudo)"
  exit 1
fi

# Update system
echo "[1/8] Updating system packages..."
apt-get update -qq
apt-get upgrade -y -qq
echo "✓ System updated"

# Install required packages
echo "[2/8] Installing required packages..."
apt-get install -y -qq \
  python3 \
  python3-pip \
  python3-venv \
  git \
  postgresql-client \
  nginx \
  supervisor \
  curl \
  ufw
echo "✓ Packages installed"

# Setup firewall
echo "[3/8] Configuring firewall..."
ufw --force enable
ufw allow ssh
ufw allow 'Nginx Full'
echo "✓ Firewall configured"

# Create tradebot user
echo "[4/8] Creating tradebot user..."
if id "tradebot" &>/dev/null; then
    echo "User tradebot already exists"
else
    adduser --disabled-password --gecos "" tradebot
    echo "✓ User created"
fi

# Clone repository
echo "[5/8] Setting up application..."
REPO_DIR="/home/tradebot/TRADE-BOT"

if [ -d "$REPO_DIR" ]; then
    echo "Repository already exists, updating..."
    cd "$REPO_DIR"
    sudo -u tradebot git pull
else
    echo "Cloning repository..."
    sudo -u tradebot git clone https://github.com/balorthedemon/TRADE-BOT.git "$REPO_DIR"
fi

cd "$REPO_DIR"

# Create virtual environment
echo "[6/8] Setting up Python virtual environment..."
if [ ! -d "venv" ]; then
    sudo -u tradebot python3 -m venv venv
fi
sudo -u tradebot venv/bin/pip install --upgrade pip -qq
sudo -u tradebot venv/bin/pip install -r requirements.txt -qq
echo "✓ Python environment ready"

# Setup environment file
echo "[7/8] Configuring environment..."
if [ ! -f ".env" ]; then
    sudo -u tradebot cp .env.example .env
    echo "⚠️  Please edit /home/tradebot/TRADE-BOT/.env with your configuration"
else
    echo "Environment file already exists"
fi

# Setup Supervisor
echo "[8/8] Configuring Supervisor..."
cat > /etc/supervisor/conf.d/tradebot.conf << 'EOF'
[program:tradebot-worker]
command=/home/tradebot/TRADE-BOT/venv/bin/python bot.py
directory=/home/tradebot/TRADE-BOT
user=tradebot
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/tradebot-worker.log
stderr_logfile=/var/log/tradebot-worker.err.log
environment=PATH="/home/tradebot/TRADE-BOT/venv/bin"

[program:tradebot-api]
command=/home/tradebot/TRADE-BOT/venv/bin/gunicorn --bind 127.0.0.1:8000 --workers 2 app:app
directory=/home/tradebot/TRADE-BOT
user=tradebot
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/tradebot-api.log
stderr_logfile=/var/log/tradebot-api.err.log
environment=PATH="/home/tradebot/TRADE-BOT/venv/bin"
EOF

supervisorctl reread
supervisorctl update
echo "✓ Supervisor configured"

# Setup Nginx
echo "Configuring Nginx..."
cat > /etc/nginx/sites-available/tradebot << 'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /health {
        proxy_pass http://127.0.0.1:8000/health;
        access_log off;
    }
}
EOF

ln -sf /etc/nginx/sites-available/tradebot /etc/nginx/sites-enabled/tradebot
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx
echo "✓ Nginx configured"

echo ""
echo "=================================================="
echo "✓ Setup Complete!"
echo "=================================================="
echo ""
echo "Next Steps:"
echo "1. Edit configuration: sudo nano /home/tradebot/TRADE-BOT/.env"
echo "2. Start services: sudo supervisorctl start tradebot-worker tradebot-api"
echo "3. Check status: sudo supervisorctl status"
echo "4. View logs: sudo tail -f /var/log/tradebot-worker.log"
echo ""
echo "API will be available at: http://$(curl -s ifconfig.me)"
echo ""
echo "Useful commands:"
echo "  - Restart services: sudo supervisorctl restart tradebot-worker tradebot-api"
echo "  - View logs: sudo supervisorctl tail -f tradebot-worker"
echo "  - Update code: cd /home/tradebot/TRADE-BOT && sudo -u tradebot git pull && sudo supervisorctl restart all"
echo ""
echo "⚠️  Important: Configure your .env file before starting!"
echo "=================================================="
