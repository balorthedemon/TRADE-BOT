# TRADE-BOT 🤖💹

An automated cryptocurrency trading bot designed for deployment on DigitalOcean. This bot supports multiple exchanges, paper trading, and live trading with comprehensive monitoring and alerting capabilities.

## Features

- 🔄 **Multi-Exchange Support**: Compatible with major cryptocurrency exchanges via CCXT
- 📊 **Paper Trading**: Test strategies without risking real money
- 🔐 **Secure**: Environment-based configuration for API keys
- 📈 **Monitoring Dashboard**: Web-based API for monitoring trades and performance
- 🗄️ **Database Integration**: PostgreSQL for trade history and analytics
- 🚀 **Easy Deployment**: Pre-configured for DigitalOcean App Platform
- ⚡ **Scalable**: Built to handle multiple trading pairs and strategies
- 🔔 **Notifications**: Optional Telegram alerts for trades and errors

## Quick Start

> 🚀 **Want to deploy in 5 minutes?** Check out our [Quick Start Guide](QUICKSTART.md)

### Prerequisites

- Python 3.9+
- DigitalOcean account (for deployment)
- Exchange API credentials (Binance, Coinbase, etc.)

### Local Development

1. **Clone the repository**
   ```bash
   git clone https://github.com/balorthedemon/TRADE-BOT.git
   cd TRADE-BOT
   ```

2. **Create virtual environment**
   ```bash
   python3 -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment variables**
   ```bash
   cp .env.example .env
   # Edit .env with your credentials
   nano .env
   ```

5. **Run the bot**
   ```bash
   # Start the trading bot worker
   python bot.py
   
   # In another terminal, start the API/Dashboard
   python app.py
   ```

6. **Access the API**
   - API will be available at `http://localhost:8080`
   - Health check: `http://localhost:8080/health`
   - Status: `http://localhost:8080/api/status`

## Deployment to DigitalOcean

This bot is optimized for DigitalOcean deployment. See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions.

### Quick Deploy to App Platform

1. Fork this repository
2. Log in to [DigitalOcean](https://cloud.digitalocean.com/)
3. Go to **Apps** → **Create App**
4. Connect your GitHub repository
5. DigitalOcean will auto-detect the configuration from `.do/app.yaml`
6. Add your environment variables (API keys, etc.)
7. Click **Deploy**

**Estimated Cost**: Starting at ~$5-12/month for the app + ~$15/month for managed database

### Deployment Options

1. **App Platform** (Recommended): Fully managed, auto-scaling, easy deployment
2. **Droplets**: Virtual machines for more control and customization
3. **Kubernetes**: For advanced orchestration needs

See [DEPLOYMENT.md](DEPLOYMENT.md) for complete deployment guides for each option.

## Configuration

### Environment Variables

Create a `.env` file based on `.env.example`:

#### Required Variables
```bash
API_KEY=your_exchange_api_key
API_SECRET=your_exchange_api_secret
SECRET_KEY=random_secret_for_flask
DATABASE_URL=postgresql://user:pass@host:port/db
```

#### Trading Configuration
```bash
EXCHANGE_NAME=binance          # Exchange to use
BOT_MODE=paper                 # paper or live
TRADING_PAIR=BTC/USDT         # Trading pair
TRADE_AMOUNT=100              # Amount per trade
UPDATE_INTERVAL=60            # Seconds between updates
```

#### Optional Features
```bash
# Telegram Notifications
ENABLE_NOTIFICATIONS=true
TELEGRAM_BOT_TOKEN=your_token
TELEGRAM_CHAT_ID=your_chat_id

# DigitalOcean Spaces (for data storage)
DO_SPACES_KEY=your_spaces_key
DO_SPACES_SECRET=your_spaces_secret
```

See `.env.example` for all available options.

## API Endpoints

### Health & Status
- `GET /` - API information
- `GET /health` - Health check (for monitoring)
- `GET /api/status` - Bot status and configuration

### Trading Data
- `GET /api/trades` - Recent trades
- `GET /api/balance` - Account balance
- `GET /api/stats` - Trading statistics

## Architecture

```
┌─────────────────┐
│   Trading Bot   │  ← Main worker (bot.py)
│     Worker      │     Executes trades
└────────┬────────┘
         │
         ├──────────┐
         ▼          ▼
    ┌────────┐  ┌──────────┐
    │Exchange│  │PostgreSQL│
    │  API   │  │ Database │
    └────────┘  └──────────┘
                     ▲
                     │
              ┌──────┴───────┐
              │  Flask API   │  ← Web API (app.py)
              │  Dashboard   │     Monitoring & Control
              └──────────────┘
```

## Project Structure

```
TRADE-BOT/
├── .do/
│   └── app.yaml              # DigitalOcean App Platform config
├── .env.example              # Environment variables template
├── .gitignore               # Git ignore rules
├── bot.py                   # Main trading bot worker
├── app.py                   # Flask API/Dashboard
├── requirements.txt         # Python dependencies
├── DEPLOYMENT.md           # Deployment guide
└── README.md               # This file
```

## Security Best Practices

⚠️ **Important Security Considerations**

1. **Never commit secrets**: Keep API keys in `.env` file (excluded by .gitignore)
2. **Use paper trading first**: Always test with `BOT_MODE=paper` before live trading
3. **Enable 2FA**: On both exchange and DigitalOcean accounts
4. **Restrict API permissions**: Only enable required exchange API permissions
5. **Monitor regularly**: Review logs and trades daily
6. **Start small**: Begin with small trade amounts
7. **Use secure connections**: Always connect to databases with SSL/TLS

## Development

### Running Tests
```bash
pytest
pytest --cov  # With coverage
```

### Code Style
```bash
# Format code
black .

# Lint
flake8 .
```

## Monitoring

### Logs

**App Platform**: View logs in DigitalOcean console under Runtime Logs

**Local Development**:
```bash
# Bot logs
tail -f logs/bot.log

# API logs
tail -f logs/api.log
```

### Metrics

Monitor key metrics:
- Trade success rate
- Profit/Loss
- API response times
- System resource usage

## Troubleshooting

### Common Issues

**Bot won't start**
- Verify API credentials in `.env`
- Check exchange API permissions
- Review logs for specific errors

**Database connection failed**
- Verify `DATABASE_URL` is correct
- Check database firewall rules
- Ensure database is running

**Trades not executing**
- Confirm `BOT_MODE` setting
- Check exchange API status
- Verify account balance

See [DEPLOYMENT.md](DEPLOYMENT.md) for more troubleshooting tips.

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## Roadmap

- [ ] Advanced trading strategies
- [ ] Machine learning integration
- [ ] Multi-pair trading
- [ ] Web dashboard UI
- [ ] Mobile app integration
- [ ] Advanced risk management
- [ ] Backtesting framework

## Disclaimer

⚠️ **Trading Disclaimer**

This software is for educational purposes only. Trading cryptocurrencies carries significant risk of loss. This bot is provided "as-is" without any warranties. The authors are not responsible for any financial losses incurred while using this software.

**Key Points**:
- Never invest more than you can afford to lose
- Always start with paper trading
- Thoroughly test any strategy before live deployment
- Monitor your bot regularly
- Understand the risks of automated trading

## Support

- 📖 **Documentation**: [DEPLOYMENT.md](DEPLOYMENT.md)
- 🐛 **Issues**: [GitHub Issues](https://github.com/balorthedemon/TRADE-BOT/issues)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/balorthedemon/TRADE-BOT/discussions)
- 📧 **Contact**: Open an issue for questions

## License

This project is provided as-is for educational purposes.

---

**Made with ❤️ for the crypto trading community**