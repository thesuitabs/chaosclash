# Game Mechanics - Chaos Clash

## 🎯 Core Gameplay

### Objective
Reduce your opponent's HP to 0 using strategic card play while managing your energy and defending against attacks.

## 🃏 Card System

### Card Types

#### Strike Card
- **Cost**: 1 Energy
- **Effect**: Deal 6 damage to opponent
- **Strategy**: Basic attack, energy efficient

#### Defend Card  
- **Cost**: 1 Energy
- **Effect**: Gain 5 block
- **Strategy**: Reduce incoming damage, stacks with existing block

#### Fireball Card
- **Cost**: 2 Energy  
- **Effect**: Deal 12 damage to opponent
- **Strategy**: High damage but expensive, use when you have energy

#### Heal Card
- **Cost**: 1 Energy
- **Effect**: Restore 8 HP
- **Strategy**: Recover from damage, maximum 50 HP

### Deck Composition
Each player gets an identical deck:
- 7x Strike cards
- 5x Defend cards  
- 3x Fireball cards
- 2x Heal cards
- **Total**: 17 cards

## ⚡ Energy System

### Energy Mechanics
- **Starting Energy**: 3
- **Energy per Turn**: +1 (maximum 10)
- **Energy Usage**: Consumed when playing cards
- **Strategy**: Manage energy for powerful combinations

### Energy Costs
- Strike: 1 energy
- Defend: 1 energy
- Fireball: 2 energy
- Heal: 1 energy

## 🛡️ Block System

### Block Mechanics
- **Block Sources**: Defend cards (+5 block)
- **Damage Reduction**: Block absorbs damage before HP
- **Block Decay**: Reduces by half each turn (rounded down)
- **Stacking**: Multiple defend cards stack block

### Block Examples
- Turn 1: Play Defend → 5 block
- Turn 2: 5 block → 2 block (decay), play Defend → 7 block total
- Turn 3: 7 block → 3 block (decay)

## ❤️ Health System

### HP Mechanics
- **Starting HP**: 50
- **Maximum HP**: 50 (healing cannot exceed)
- **Damage**: Reduces HP after block absorption
- **Win Condition**: First player to reach 0 HP loses

### Damage Calculation
```
Incoming Damage = Card Damage
Blocked Damage = min(Incoming Damage, Current Block)
HP Damage = Incoming Damage - Blocked Damage
New HP = Current HP - HP Damage
New Block = Current Block - Blocked Damage
```

## 🎲 Turn System

### Turn Structure
1. **Energy Phase**: Gain 1 energy (max 10)
2. **Block Decay**: Current block ÷ 2 (rounded down)
3. **Action Phase**: Play cards from hand
4. **End Turn**: Pass to opponent

### Turn Timer
- **Time Limit**: 1 hour per turn
- **Timeout**: Automatic loss if no action taken
- **Grace Period**: 5 minutes warning before timeout

## 🎯 Challenge System

### Challenge Tiers

#### Shrimp Tier
- **Stake**: 1 SUI
- **Target**: Casual players
- **Risk**: Low

#### Dolphin Tier  
- **Stake**: 5 SUI
- **Target**: Intermediate players
- **Risk**: Medium

#### Whale Tier
- **Stake**: 10 SUI
- **Target**: High-stakes players
- **Risk**: High

### Challenge Flow
1. **Create Challenge**: Player posts challenge with stake
2. **Challenge Expiry**: 24 hours if not accepted
3. **Accept Challenge**: Opponent matches stake
4. **Battle Start**: Combined stakes become prize pot
5. **Winner Takes All**: Victor receives full pot

## 🏆 ELO Rating System

### Rating Calculation
- **Starting ELO**: 1200
- **K-Factor**: 32 (adjusts based on rating difference)
- **Rating Range**: 100 (minimum) to 3000 (maximum)

### Rank Tiers
- **Bronze**: < 800 ELO
- **Silver**: 800-999 ELO  
- **Gold**: 1000-1199 ELO
- **Platinum**: 1200-1399 ELO
- **Diamond**: 1400-1599 ELO
- **Master**: 1600-1799 ELO
- **Grandmaster**: 1800-1999 ELO
- **Legend**: 2000+ ELO

### ELO Changes
```
Expected Score = 1 / (1 + 10^((Opponent ELO - Player ELO) / 400))
New ELO = Old ELO + K-Factor × (Actual Score - Expected Score)
```

## 🎲 Randomness & Fairness

### Deterministic Deck Generation
- **Seed Source**: Match ID + Player Address + Role
- **Identical Decks**: Both players get same cards
- **Fair Shuffling**: Cryptographically secure randomization
- **Anti-Cheat**: No manipulation possible

### RNG Implementation
```
Seed = Hash(Match ID + Player Address + Role)
Deck = Shuffle(Standard Deck, Seed)
Hand = Draw(5 cards, Deck)
```

## 🔒 Anti-Cheat Measures

### Smart Contract Security
- **Turn Validation**: Only current player can act
- **Card Validation**: Only valid cards can be played
- **Energy Validation**: Sufficient energy required
- **Timeout Protection**: Automatic loss for inactive players

### Deterministic Gameplay
- **Identical Decks**: Same cards for both players
- **Transparent RNG**: Verifiable randomness
- **On-Chain State**: All game state stored on blockchain
- **Immutable History**: Complete game log preserved

## 📊 Statistics Tracking

### Player Stats
- **Games Played**: Total matches
- **Wins/Losses**: Win-loss record
- **Win Rate**: Percentage of games won
- **Current Streak**: Consecutive wins
- **Best Streak**: Longest win streak
- **Total Earnings**: SUI tokens earned
- **Net Profit**: Earnings minus losses

### Global Stats
- **Total Players**: Registered users
- **Active Players**: Recent activity
- **Total Matches**: Games completed
- **Total Volume**: SUI tokens wagered

## 🎮 Strategy Tips

### Energy Management
- Save energy for powerful Fireball combos
- Don't waste energy on unnecessary heals
- Plan ahead for multi-card turns

### Block Strategy
- Use Defend cards before taking damage
- Stack block for big incoming attacks
- Remember block decays each turn

### Card Timing
- Heal when low on HP but safe from immediate death
- Use Fireball when opponent has low block
- Strike consistently for steady pressure

### Psychological Warfare
- Vary your play patterns
- Bluff with energy management
- Time your moves strategically

---

**Master these mechanics to dominate the Ancient Order of Absurdity! 🐙⚔️**

