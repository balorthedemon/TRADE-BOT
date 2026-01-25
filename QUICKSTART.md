# Quick Start Guide - DigitalOcean Deployment

## 🚀 Fastest Way to Deploy (5 minutes)

### Prerequisites
- DigitalOcean account
- Exchange API credentials (Binance, Coinbase, etc.)
- GitHub account

### Step 1: Fork the Repository
1. Go to https://github.com/balorthedemon/TRADE-BOT
2. Click "Fork" in the top right

### Step 2: Deploy to App Platform
1. Log in to [DigitalOcean](https://cloud.digitalocean.com/)
2. Click **Apps** → **Create App**
3. Select **GitHub** as source
4. Choose your forked `TRADE-BOT` repository
5. Select branch: `main`
6. DigitalOcean auto-detects `.do/app.yaml` ✓

### Step 3: Configure Environment Variables
In the App Platform setup, add these **required** variables:

```bash
API_KEY=your_exchange_api_key
API_SECRET=your_exchange_api_secret
SECRET_KEY=generate-random-secret-32-chars
```

For paper trading (recommended first), these are already set:
- `BOT_MODE=paper`
- `EXCHANGE_NAME=binance`

### Step 4: Add Database (Optional)
If you want to store trade history:
1. In App Platform setup, add a **PostgreSQL** database
2. `DATABASE_URL` is auto-configured

### Step 5: Deploy!
1. Review settings
2. Click **Create Resources**
3. Wait ~5 minutes for build
4. Your bot is live! 🎉

### Step 6: Verify
1. Check **Runtime Logs** in DigitalOcean console
2. Visit your app URL: `https://trade-bot-xxxxx.ondigitalocean.app`
3. Health check: `/health` endpoint should return `{"status": "healthy"}`

## 💰 Cost
- **Basic Setup**: ~$5-12/month for app
- **With Database**: +$15/month for managed PostgreSQL
- **Total**: ~$20-27/month

## 📊 Next Steps

### Start Trading
1. **Paper Trading First** (Safe testing):
   - Default `BOT_MODE=paper` - no real money
   - Monitor logs to verify bot behavior
   
2. **Go Live** (When ready):
   - Change `BOT_MODE=live` in environment variables
   - Start with small `TRADE_AMOUNT`
   - Monitor closely!

### Monitor Your Bot
- **Logs**: Apps → Your App → Runtime Logs
- **Metrics**: Apps → Your App → Insights
- **API**: `https://your-app-url/api/status`

### Configure Notifications
Add Telegram alerts (optional):
```bash
ENABLE_NOTIFICATIONS=true
TELEGRAM_BOT_TOKEN=your_bot_token
TELEGRAM_CHAT_ID=your_chat_id
```

## 📚 Full Documentation
- **Complete Guide**: [DEPLOYMENT.md](DEPLOYMENT.md)
- **Configuration**: [README.md](README.md)
- **Support**: [GitHub Issues](https://github.com/balorthedemon/TRADE-BOT/issues)

## ⚠️ Important Warnings
1. **Never invest more than you can afford to lose**
2. **Always start with paper trading**
3. **Never commit API keys to git**
4. **Monitor your bot regularly**
5. **Understand the risks of automated trading**

## 🔧 Alternative Deployments

### Local Development
```bash
git clone https://github.com/YOUR_USERNAME/TRADE-BOT.git
cd TRADE-BOT
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env with your settings
python bot.py
```

### Docker
```bash
docker-compose up -d
```

### Droplet (VM)
```bash
curl -sSL https://raw.githubusercontent.com/balorthedemon/TRADE-BOT/main/setup-droplet.sh | sudo bash
```

---

**Need Help?** Check [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions or open an [issue](https://github.com/balorthedemon/TRADE-BOT/issues).
