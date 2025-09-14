# Deployment Guide - Chaos Clash

## 🚀 Smart Contract Deployment

### Prerequisites
- Sui CLI installed (`brew install sui`)
- Sui wallet configured
- Testnet SUI for gas fees

### Step 1: Configure Sui Client
```bash
sui client new-env --alias testnet --rpc https://fullnode.testnet.sui.io:443
sui client switch --env testnet
```

### Step 2: Deploy Contracts
```bash
cd contracts/
sui move build
sui client publish --gas-budget 100000000
```

### Step 3: Save Contract Addresses
After deployment, save the package ID and object IDs for:
- Battle module
- Escrow module  
- Leaderboard module
- RNG module

## 🌐 Frontend Deployment

### Option 1: Pinata + SuiNS (Recommended)

#### Prerequisites
- Pinata account (pinata.cloud)
- SuiNS domain registered
- Contract addresses from deployment

#### Step 1: Build Frontend
```bash
cd frontend/
pnpm install
pnpm run build
```

#### Step 2: Update Contract Addresses
Edit `src/config/contracts.js` with your deployed contract addresses:
```javascript
export const CONTRACTS = {
  BATTLE: "0x...",
  ESCROW: "0x...", 
  LEADERBOARD: "0x...",
  RNG: "0x..."
}
```

#### Step 3: Upload to Pinata
1. Zip the `dist/` folder
2. Upload to Pinata IPFS
3. Get the IPFS hash

#### Step 4: Connect to SuiNS
1. Go to your SuiNS domain settings
2. Set content hash to your IPFS hash
3. Your game is now live!

### Option 2: Traditional Hosting

#### Vercel
```bash
cd frontend/
pnpm run build
npx vercel --prod
```

#### Netlify
```bash
cd frontend/
pnpm run build
# Upload dist/ folder to Netlify
```

## 🔧 Configuration

### Environment Variables
Create `frontend/.env`:
```
VITE_SUI_NETWORK=testnet
VITE_BATTLE_CONTRACT=0x...
VITE_ESCROW_CONTRACT=0x...
VITE_LEADERBOARD_CONTRACT=0x...
VITE_RNG_CONTRACT=0x...
```

### Wallet Integration
The frontend is configured for:
- Sui Wallet
- Suiet Wallet  
- Ethos Wallet

## 🧪 Testing

### Local Testing
```bash
# Start local Sui network
sui start

# Deploy to local network
sui client publish --gas-budget 100000000

# Test frontend
cd frontend/
pnpm run dev
```

### Testnet Testing
1. Deploy contracts to testnet
2. Update frontend config
3. Test with testnet SUI
4. Verify all game flows work

## 📊 Monitoring

### Contract Events
Monitor these events:
- `MatchCreated`
- `CardPlayed`
- `MatchEnded`
- `ChallengeCreated`
- `ChallengeAccepted`

### Frontend Analytics
Add analytics to track:
- Wallet connections
- Challenges created
- Battles completed
- User retention

## 🔒 Security

### Smart Contract Security
- All contracts have been tested for compilation
- Proper access controls implemented
- Timeout protections in place
- Anti-cheat mechanisms active

### Frontend Security
- No private keys stored
- All transactions signed by user wallet
- Input validation on all forms
- HTTPS required for production

## 🚨 Troubleshooting

### Common Issues

**Contract deployment fails:**
- Check gas budget (increase if needed)
- Verify Sui CLI is latest version
- Ensure wallet has sufficient SUI

**Frontend won't connect to contracts:**
- Verify contract addresses in config
- Check network configuration
- Ensure wallet is on correct network

**Game mechanics not working:**
- Check browser console for errors
- Verify wallet permissions
- Test with fresh wallet/account

## 📈 Scaling

### Performance Optimization
- Use CDN for static assets
- Implement caching strategies
- Optimize images and assets
- Consider server-side rendering

### Feature Additions
- Tournament system
- NFT card collections
- Seasonal events
- Mobile app version

---

**Your Chaos Clash deployment is ready! 🐙⚔️**

