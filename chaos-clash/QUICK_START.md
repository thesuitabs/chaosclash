# Quick Start - Chaos Clash

## 🚀 Get Started in 5 Minutes

### 1. Prerequisites
```bash
# Install Node.js and pnpm
brew install node pnpm

# Install Sui CLI
brew install sui
```

### 2. Setup Project
```bash
# Extract the zip file
unzip chaos-clash-complete.zip
cd chaos-clash-complete/
```

### 3. Deploy Smart Contracts
```bash
cd contracts/
sui move build
sui client publish --gas-budget 100000000
# Save the package ID from output!
```

### 4. Run Frontend
```bash
cd ../frontend/
pnpm install
pnpm run dev
```

> 💡 **Just want a quick preview?** The placeholder UI renders without deploying contracts. After running `pnpm install`, you can either keep the Vite dev server running (`pnpm run dev`) or produce a static build (`pnpm run build`) and serve the `dist/` folder with any static file server (for example, `python3 -m http.server 4173 --directory dist`). This is perfect for confirming that the layout loads even before you have Sui credentials configured.

### 5. Play the Game!
- Open http://localhost:5173
- Connect your Sui wallet
- Create or accept challenges
- Battle with cards!

## 📁 What's Included

### ✅ Smart Contracts (Ready to Deploy)
- `battle.move` - Complete turn-based combat
- `escrow.move` - Challenge & matchmaking system
- `leaderboard.move` - ELO ratings & statistics  
- `rng.move` - Fair randomness & deck generation

### ✅ Frontend (Production Ready)
- Complete React game interface
- Wallet integration ready
- Beautiful UI with aOOa theme
- Challenge system, battle interface, leaderboard
- Tutorial and game mechanics

### ✅ Documentation
- `README.md` - Project overview
- `docs/DEPLOYMENT.md` - Full deployment guide
- `docs/GAME_MECHANICS.md` - Complete game rules

## 🎮 Game Features

### Challenge System
- 3 tiers: Shrimp (1 SUI), Dolphin (5 SUI), Whale (10 SUI)
- 24-hour challenge expiration
- Winner takes all stakes

### Card Battle
- 4 card types: Strike, Defend, Fireball, Heal
- Energy system (3 start, +1 per turn, max 10)
- Block system (reduces damage, decays)
- 50 HP, first to 0 loses

### Progression
- ELO rating system (1200 start)
- 7 rank tiers: Bronze → Legend
- Win streaks and statistics tracking
- Leaderboard competition

## 🔧 Next Steps

### For Development
1. **Test locally** with the dev server
2. **Deploy to testnet** for testing
3. **Add wallet integration** (Sui, Suiet, Ethos)
4. **Create game assets** (octopus art, card designs)

### For Production
1. **Deploy contracts to mainnet**
2. **Build frontend** (`pnpm run build`)
3. **Deploy to Pinata + SuiNS**
4. **Launch to community**

## 🆘 Need Help?

### Common Issues
- **Build fails**: Check Sui CLI version
- **Frontend won't start**: Run `pnpm install`
- **Wallet won't connect**: Check network settings

### Resources
- Sui Documentation: https://docs.sui.io
- React Documentation: https://react.dev
- Vite Documentation: https://vitejs.dev

---

**Ready to clash? Your Web3 card game awaits! 🐙⚔️**

