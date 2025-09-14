# Chaos Clash - Web3 Card Battle Game

**Ancient Order of Absurdity (aOOa)**

A turn-based card battle game built on the Sui blockchain featuring octopus characters, strategic gameplay, and real SUI token stakes.

## 🎮 Game Overview

**Chaos Clash** is a Web3 card game where players:
- Challenge each other with SUI token stakes (1, 5, or 10 SUI)
- Battle using 4 card types: Strike, Defend, Fireball, Heal
- Compete in an ELO-based ranking system
- Earn SUI tokens by winning battles

## 📁 Project Structure

```
chaos-clash-complete/
├── contracts/          # Sui Move smart contracts
│   ├── battle.move     # Turn-based combat system
│   ├── escrow.move     # Challenge & matchmaking
│   ├── leaderboard.move # ELO ratings & statistics
│   ├── rng.move        # Fair randomness & deck generation
│   └── Move.toml       # Project configuration
├── frontend/           # React game interface
│   ├── src/
│   │   ├── App.jsx     # Main game interface
│   │   ├── App.css     # Game styling
│   │   └── components/ # UI components
│   ├── package.json    # Dependencies
│   └── index.html      # Entry point
└── docs/              # Documentation
```

## 🚀 Quick Start

### Prerequisites
- Node.js 18+ and pnpm
- Sui CLI (`brew install sui`)
- Sui wallet with testnet SUI

### 1. Smart Contracts

```bash
cd contracts/
sui move build
sui client publish --gas-budget 100000000
```

### 2. Frontend

```bash
cd frontend/
pnpm install
pnpm run dev
```

Open http://localhost:5173 to play!

## 🎯 Game Mechanics

### Cards
- **Strike**: 6 damage, 1 energy
- **Defend**: 5 block, 1 energy  
- **Fireball**: 12 damage, 2 energy
- **Heal**: 8 HP, 1 energy

### Combat System
- Players start with 50 HP, 3 energy
- Gain 1 energy per turn (max 10)
- Block reduces damage, decays by half each turn
- First to 0 HP loses

### Challenge Tiers
- **Shrimp**: 1 SUI stake
- **Dolphin**: 5 SUI stake
- **Whale**: 10 SUI stake

## 🏆 Features

### Smart Contracts
- ✅ Complete turn-based battle system
- ✅ Secure escrow for challenges
- ✅ ELO rating system with 7 rank tiers
- ✅ Deterministic fair randomness
- ✅ Anti-cheat protection
- ✅ Timeout handling

### Frontend
- ✅ Beautiful game interface
- ✅ Wallet integration ready
- ✅ Challenge creation/acceptance
- ✅ Battle interface with card play
- ✅ Leaderboard and statistics
- ✅ Tutorial system
- ✅ Responsive design

## 🔧 Development

### Testing Contracts
```bash
cd contracts/
sui move test
```

### Building Frontend
```bash
cd frontend/
pnpm run build
```

### Deployment
- Contracts: Deploy to Sui testnet/mainnet
- Frontend: Deploy via Pinata + SuiNS

## 📊 Contract Architecture

### Battle Module
- `create_match()` - Initialize new battle
- `play_card()` - Execute card actions
- `end_turn()` - Switch players
- `determine_winner()` - Handle game end

### Escrow Module  
- `create_challenge()` - Post challenge with stake
- `accept_challenge()` - Match stake and start battle
- `cancel_challenge()` - Refund expired challenges

### Leaderboard Module
- `update_elo()` - Calculate rating changes
- `record_match()` - Track statistics
- `get_leaderboard()` - Fetch rankings

### RNG Module
- `derive_seed()` - Deterministic randomness
- `generate_deck()` - Fair card distribution
- `shuffle_cards()` - Randomize order

## 🎨 Art & Assets

The game features octopus characters in various themes:
- Retro (afro, sunglasses, colorful shirt)
- Space (astronaut suit, helmet)
- Royal (crown, cape, formal attire)

## 🌐 Deployment

### Smart Contracts
```bash
sui client publish --gas-budget 100000000
```

### Frontend (Pinata + SuiNS)
1. Build: `pnpm run build`
2. Upload dist/ to Pinata IPFS
3. Connect to SuiNS domain

## 📝 License

MIT License - Ancient Order of Absurdity

## 🤝 Contributing

Built for the aOOa ecosystem on Sui blockchain.

---

**Ready to clash? Connect your wallet and start battling!** 🐙⚔️

