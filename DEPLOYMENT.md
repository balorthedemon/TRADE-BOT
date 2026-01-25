# DigitalOcean Deployment Guide for TRADE-BOT

This guide provides step-by-step instructions for deploying the TRADE-BOT application on DigitalOcean.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Deployment Options](#deployment-options)
- [Option 1: App Platform Deployment (Recommended)](#option-1-app-platform-deployment-recommended)
- [Option 2: Droplet Deployment](#option-2-droplet-deployment)
- [Database Setup](#database-setup)
- [Environment Variables](#environment-variables)
- [Post-Deployment Configuration](#post-deployment-configuration)
- [Monitoring and Maintenance](#monitoring-and-maintenance)

## Prerequisites

Before deploying, ensure you have:

1. A DigitalOcean account
2. GitHub account with this repository
3. Exchange API credentials (e.g., Binance, Coinbase)
4. Basic understanding of trading bot operations

## Deployment Options

### Architecture Overview

The TRADE-BOT can be deployed using two main approaches:

1. **App Platform** (Recommended): Fully managed platform-as-a-service
2. **Droplets**: Virtual machines for more control

## Option 1: App Platform Deployment (Recommended)

App Platform is the easiest way to deploy and automatically handles scaling, SSL, and updates.

### Step 1: Prepare Your Repository

Ensure your repository has the following files (already included):
- `.do/app.yaml` - App Platform configuration
- `requirements.txt` - Python dependencies
- `.env.example` - Environment variable template

### Step 2: Create App in DigitalOcean

1. Log in to [DigitalOcean](https://cloud.digitalocean.com/)
2. Navigate to **Apps** in the left sidebar
3. Click **Create App**
4. Choose **GitHub** as the source
5. Authorize DigitalOcean to access your GitHub account
6. Select the `balorthedemon/TRADE-BOT` repository
7. Select your branch (e.g., `main`)
8. DigitalOcean will automatically detect the `.do/app.yaml` configuration

### Step 3: Configure Environment Variables

In the App Platform console, navigate to **Settings > Environment Variables** and add:

**Required Variables:**
```
API_KEY=your_exchange_api_key
API_SECRET=your_exchange_api_secret
SECRET_KEY=generate_a_random_secret_key
DATABASE_URL=postgresql://user:pass@host:port/db
```

**Optional Variables:**
```
EXCHANGE_NAME=binance
BOT_MODE=paper
TRADING_PAIR=BTC/USDT
TRADE_AMOUNT=100
UPDATE_INTERVAL=60
LOG_LEVEL=INFO
ENABLE_NOTIFICATIONS=false
TELEGRAM_BOT_TOKEN=your_telegram_bot_token
TELEGRAM_CHAT_ID=your_telegram_chat_id
```

### Step 4: Configure Database

You have two options:

#### A. Use DigitalOcean Managed Database (Recommended)

1. In App Platform, go to **Create > Database**
2. Select **PostgreSQL** version 15
3. Choose your region (same as app for low latency)
4. Select plan based on your needs:
   - **Basic**: $15/month for development
   - **Professional**: Production-ready with high availability
5. The `DATABASE_URL` will be automatically added to your app's environment variables

#### B. Use External Database

If you prefer an external database, manually set the `DATABASE_URL` environment variable:
```
DATABASE_URL=postgresql://user:password@host:port/database?sslmode=require
```

### Step 5: Deploy

1. Review your configuration
2. Click **Create Resources**
3. Wait for the build and deployment (typically 5-10 minutes)
4. Once deployed, you'll receive an app URL (e.g., `https://trade-bot-xxxxx.ondigitalocean.app`)

### Step 6: Verify Deployment

1. Check the **Runtime Logs** in the App Platform console
2. Verify the health endpoint: `https://your-app-url/health`
3. Monitor for any errors in the logs

## Option 2: Droplet Deployment

For more control or custom requirements, deploy on a Droplet.

### Step 1: Create a Droplet

1. Go to **Create > Droplets** in DigitalOcean
2. Choose distribution: **Ubuntu 22.04 LTS**
3. Select plan:
   - **Basic**: $6/month (1GB RAM) - minimum
   - **Basic**: $12/month (2GB RAM) - recommended
4. Choose a datacenter region close to your exchange's servers
5. Add SSH keys for secure access
6. Click **Create Droplet**

### Step 2: Initial Server Setup

SSH into your droplet:
```bash
ssh root@your_droplet_ip
```

Update the system:
```bash
apt update && apt upgrade -y
```

Install required packages:
```bash
apt install -y python3 python3-pip python3-venv git postgresql-client nginx supervisor
```

### Step 3: Setup Application

Create a deployment user:
```bash
adduser --disabled-password --gecos "" tradebot
su - tradebot
```

Clone the repository:
```bash
git clone https://github.com/balorthedemon/TRADE-BOT.git
cd TRADE-BOT
```

Create virtual environment:
```bash
python3 -m venv venv
source venv/bin/activate
```

Install dependencies:
```bash
pip install -r requirements.txt
```

### Step 4: Configure Environment

Copy and edit environment file:
```bash
cp .env.example .env
nano .env
```

Fill in your configuration values.

### Step 5: Setup Process Manager (Supervisor)

Exit to root user and create supervisor config:
```bash
exit
nano /etc/supervisor/conf.d/tradebot.conf
```

Add this configuration:
```ini
[program:tradebot-worker]
command=/home/tradebot/TRADE-BOT/venv/bin/python bot.py
directory=/home/tradebot/TRADE-BOT
user=tradebot
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/tradebot-worker.log

[program:tradebot-api]
command=/home/tradebot/TRADE-BOT/venv/bin/gunicorn --bind 127.0.0.1:8000 --workers 2 app:app
directory=/home/tradebot/TRADE-BOT
user=tradebot
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/tradebot-api.log
```

Start supervisor:
```bash
supervisorctl reread
supervisorctl update
supervisorctl status
```

### Step 6: Setup Nginx (Optional - for API/Dashboard)

Create nginx configuration:
```bash
nano /etc/nginx/sites-available/tradebot
```

Add:
```nginx
server {
    listen 80;
    server_name your_domain.com;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

Enable the site:
```bash
ln -s /etc/nginx/sites-available/tradebot /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```

## Database Setup

### Using DigitalOcean Managed Database

1. Go to **Databases** in DigitalOcean
2. Click **Create Database Cluster**
3. Select **PostgreSQL** version 15
4. Choose your region and plan
5. Once created, go to **Connection Details**
6. Copy the connection string and add to your environment variables
7. Create the database schema:

```bash
# From your local machine or droplet
psql "postgresql://doadmin:password@db-name.db.ondigitalocean.com:25060/defaultdb?sslmode=require"

# Create tables (adjust based on your schema)
CREATE TABLE trades (
    id SERIAL PRIMARY KEY,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    pair VARCHAR(20),
    side VARCHAR(10),
    price DECIMAL(18, 8),
    amount DECIMAL(18, 8),
    status VARCHAR(20)
);
```

### Security Best Practices

1. **Restrict database access**: Add your app's IP to the trusted sources
2. **Use SSL**: Always connect with `sslmode=require`
3. **Regular backups**: Enable daily automated backups in database settings

## Environment Variables

### Required Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `API_KEY` | Exchange API key | `abc123...` |
| `API_SECRET` | Exchange API secret | `xyz789...` |
| `SECRET_KEY` | Application secret key | `random-secret-string` |
| `DATABASE_URL` | PostgreSQL connection string | `postgresql://...` |

### Optional Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `EXCHANGE_NAME` | Crypto exchange to use | `binance` |
| `BOT_MODE` | Trading mode | `paper` |
| `TRADING_PAIR` | Trading pair | `BTC/USDT` |
| `TRADE_AMOUNT` | Amount per trade in quote currency | `100` |
| `UPDATE_INTERVAL` | Update interval in seconds | `60` |
| `LOG_LEVEL` | Logging level | `INFO` |
| `MAX_POSITIONS` | Maximum concurrent positions | `3` |
| `STOP_LOSS_PERCENTAGE` | Stop loss percentage | `2` |
| `TAKE_PROFIT_PERCENTAGE` | Take profit percentage | `5` |

## Post-Deployment Configuration

### 1. Enable Notifications (Optional)

To receive trading notifications via Telegram:

1. Create a Telegram bot using [@BotFather](https://t.me/botfather)
2. Get your chat ID from [@userinfobot](https://t.me/userinfobot)
3. Add to environment variables:
   ```
   ENABLE_NOTIFICATIONS=true
   TELEGRAM_BOT_TOKEN=your_bot_token
   TELEGRAM_CHAT_ID=your_chat_id
   ```

### 2. Configure Alerts

In App Platform, set up alerts for:
- Deployment failures
- High CPU/memory usage
- Application crashes

### 3. Setup Monitoring

Monitor your bot through:
- **App Platform Logs**: Real-time logs in the console
- **Metrics Dashboard**: CPU, memory, and request metrics
- **Database Monitoring**: Query performance and connections

## Monitoring and Maintenance

### Viewing Logs

**App Platform:**
```
DigitalOcean Console > Apps > Your App > Runtime Logs
```

**Droplet:**
```bash
# Worker logs
tail -f /var/log/tradebot-worker.log

# API logs
tail -f /var/log/tradebot-api.log

# Supervisor logs
supervisorctl tail -f tradebot-worker
```

### Updating the Application

**App Platform:**
- Push changes to GitHub
- Auto-deploys if `deploy_on_push: true` is set
- Or manually trigger deployment from console

**Droplet:**
```bash
su - tradebot
cd TRADE-BOT
git pull origin main
source venv/bin/activate
pip install -r requirements.txt
exit
supervisorctl restart tradebot-worker tradebot-api
```

### Scaling

**App Platform:**
- Increase `instance_count` in `.do/app.yaml`
- Upgrade `instance_size_slug` for more resources
- Push changes to auto-deploy

**Droplet:**
- Resize droplet from DigitalOcean console
- Add load balancer for multiple droplets
- Use managed database for shared state

### Backup Strategy

1. **Database**: Enable automated daily backups
2. **Configuration**: Store `.env` securely (not in git)
3. **Trade History**: Optional - backup to DigitalOcean Spaces

## Cost Estimation

### App Platform Deployment
- **App (Basic)**: ~$5-12/month
- **Managed Database (Basic)**: ~$15/month
- **Total**: ~$20-27/month

### Droplet Deployment
- **Droplet (2GB)**: $12/month
- **Managed Database (Basic)**: $15/month
- **Total**: ~$27/month

## Troubleshooting

### Common Issues

1. **Bot not starting**: Check API credentials in environment variables
2. **Database connection errors**: Verify `DATABASE_URL` and firewall rules
3. **Build failures**: Check Python version compatibility
4. **High memory usage**: Adjust `instance_size_slug` or droplet size

### Getting Help

- Check the [DigitalOcean Community](https://www.digitalocean.com/community)
- Review [App Platform Documentation](https://docs.digitalocean.com/products/app-platform/)
- Open an issue on the GitHub repository

## Security Considerations

1. **Never commit secrets**: Keep API keys in environment variables
2. **Use paper trading first**: Test with `BOT_MODE=paper`
3. **Enable 2FA**: On both DigitalOcean and exchange accounts
4. **Restrict database access**: Only allow app IP addresses
5. **Regular updates**: Keep dependencies up to date
6. **Monitor activity**: Review trades and logs regularly

## Next Steps

After deployment:

1. Monitor logs to ensure bot is running correctly
2. Start with paper trading to test strategies
3. Gradually move to live trading with small amounts
4. Set up alerts for important events
5. Regularly review and optimize trading strategy

---

**Important Disclaimer**: Trading cryptocurrencies carries risk. This bot is provided as-is without warranties. Always start with paper trading and never invest more than you can afford to lose.
