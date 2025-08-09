# StarVault ⭐

A gamified achievement and reward system built on the Stacks blockchain, where explorers embark on quests, earn star badges, and build their reputation in the StarVault universe.

## 🌟 Overview

StarVault is a smart contract-based platform that transforms goal achievement into an engaging gaming experience. Users become "Explorers" who complete quests across different zones, earn star badges for their accomplishments, and accumulate stars in their personal vault.

## ✨ Features

### Core Gameplay
- **Explorer Registration**: Create your unique profile with a custom username
- **Quest System**: Track progress across multiple zones with completion rates
- **Star Badges**: Earn achievement badges with custom titles and logs
- **Star Collection**: Accumulate stars as rewards for completed achievements
- **Vault Levels**: Progress through different levels based on your accomplishments

### Security & Validation
- Comprehensive input validation for all user interactions
- Duplicate prevention for badge awards
- Admin controls for profile management
- Safe error handling with descriptive error codes

## 🏗️ Smart Contract Architecture

### Data Structures

#### Explorer Profiles
```clarity
{
  username: (string-ascii 50),
  total-stars: uint,
  vault-level: uint,
  quests-completed: uint
}
```

#### Quest Tracking
```clarity
{
  current-zone: uint,
  progress-rate: uint,
  completed: bool
}
```

#### Star Badges
```clarity
{
  badge-title: (string-ascii 100),
  achievement-log: (string-ascii 255),
  star-reward: uint,
  earned-at: uint
}
```

### Error Codes
- `u1`: Not authorized
- `u2`: Invalid explorer
- `u3`: Insufficient credits
- `u4`: Quest not found
- `u5`: Badge already exists
- `u6`: Badge not found
- `u7`: Invalid input

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet recommended)
- STX tokens for transaction fees
- Basic understanding of Clarity smart contracts

### Deployment

1. **Clone the repository**
```bash
git clone <repository-url>
cd starvault
```

2. **Deploy to Stacks**
```bash
clarinet deploy --network testnet
```

3. **Verify deployment**
```bash
clarinet console
```

## 📖 Usage Guide

### 1. Register as an Explorer

```clarity
(contract-call? .starvault register-explorer "YourUsername")
```

**Requirements:**
- Username must be 3-50 characters
- One registration per wallet address
- Transaction fee required

### 2. Update Quest Progress

```clarity
(contract-call? .starvault update-quest-status 
  u1          ;; quest-id
  u5          ;; current-zone (1-99)
  u75         ;; progress-rate (0-100)
)
```

**Parameters:**
- `quest-id`: Unique identifier (< 1,000,000)
- `current-zone`: Zone number (1-99)
- `progress-rate`: Completion percentage (0-100%)

### 3. Earn Star Badges

```clarity
(contract-call? .starvault earn-star-badge
  u1                           ;; badge-id
  "First Quest Master"         ;; badge-title
  "Completed first quest!"     ;; achievement-log
  u100                         ;; star-reward
)
```

**Requirements:**
- Unique badge ID per explorer
- Title: 1-100 characters
- Achievement log: 1-255 characters
- Star reward must be > 0

### 4. Mint Additional Stars

```clarity
(contract-call? .starvault mint-stars u500)
```

## 🔍 Query Functions

### Get Explorer Profile
```clarity
(contract-call? .starvault get-explorer-profile 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Check Quest Progress
```clarity
(contract-call? .starvault get-quest-progress 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u1
)
```

### View Explorer Badges
```clarity
(contract-call? .starvault get-explorer-badges 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Check Star Balance
```clarity
(contract-call? .starvault get-star-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🛡️ Admin Functions

### Reset Explorer Records
```clarity
(contract-call? .starvault admin-reset-explorer-records 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Note:** Only the Vault Commander (contract deployer) can execute admin functions.

## 🧪 Testing

### Unit Tests

Create test files in `/tests` directory:

```clarity
;; tests/starvault_test.ts
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
  name: "Can register new explorer",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    
    let block = chain.mineBlock([
      Tx.contractCall('starvault', 'register-explorer', [types.ascii("TestUser")], deployer.address)
    ]);
    
    assertEquals(block.receipts.length, 1);
    assertEquals(block.receipts[0].result, types.ok(types.bool(true)));
  }
});
```

### Run Tests
```bash
clarinet test
```

## 🔒 Security Considerations

### Input Validation
- All string inputs are validated for length and content
- Numeric inputs have range restrictions
- Duplicate prevention mechanisms in place

### Access Control
- Admin functions restricted to contract deployer
- Explorer-specific data protected by wallet ownership
- No external dependencies or oracle calls

### Best Practices
- Use the `unwrap!` function for safe error handling
- Always validate inputs before processing
- Implement comprehensive error codes
- Test all edge cases thoroughly

## 🚧 Development Roadmap

### Phase 1 (Current)
- [x] Core explorer registration
- [x] Quest tracking system
- [x] Star badge achievements
- [x] Basic star vault functionality

### Phase 2 (Planned)
- [ ] Advanced quest types and categories
- [ ] Social features (explorer leaderboards)
- [ ] Badge trading marketplace
- [ ] Integration with external NFT standards

### Phase 3 (Future)
- [ ] Multi-chain support
- [ ] DAO governance for quest creation
- [ ] Staking mechanisms for star rewards
- [ ] Mobile app integration

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Setup
```bash
# Install Clarinet
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin

# Initialize project
clarinet new starvault-project
cd starvault-project
```