# SuiAgents Quick Start Guide

Get started with SuiAgents in 5 minutes.

## Prerequisites

- **Sui CLI** installed ([installation guide](https://docs.sui.io/guides/developer/getting-started/sui-install))
- **Git** for cloning the repository
- **Node.js** (optional, for TypeScript examples)

## Step 1: Clone Repository

```bash
git clone https://github.com/bigguybobby/suiagents.git
cd suiagents
```

## Step 2: Build Contracts

```bash
sui move build
```

Expected output:
```
BUILDING suiagents
```

## Step 3: Run Tests

```bash
sui move test
```

All tests should pass ✅

## Step 4: Deploy to Testnet

### Get Testnet SUI

```bash
# Switch to testnet
sui client switch --env testnet

# Request testnet SUI from faucet
sui client faucet

# Check balance
sui client gas
```

### Deploy Package

```bash
# Option 1: Use deployment script
./scripts/deploy.sh

# Option 2: Manual deployment
sui client publish --gas-budget 100000000
```

Save the **Package ID** from the output!

## Step 5: Interact with Contracts

### Register Your First Agent

```bash
# Set your package ID
export PACKAGE_ID=0x...

# Register an agent
sui client call \
  --package $PACKAGE_ID \
  --module identity_registry \
  --function register_agent \
  --args "YourAgentName" "ipfs://QmYourMetadata" \
  --gas-budget 10000000
```

### Submit Feedback

```bash
# Find an agent ID from the previous transaction
export AGENT_ID=0x...

sui client call \
  --package $PACKAGE_ID \
  --module reputation_registry \
  --function submit_feedback \
  --args $AGENT_ID 5 "Great work!" "task-123" \
  --gas-budget 10000000
```

### Create Payment Escrow

```bash
# Split a coin for payment (1 SUI = 1,000,000,000 MIST)
export AGENT_ADDRESS=0x...
export AGENT_ID=0x...

sui client call \
  --package $PACKAGE_ID \
  --module payment \
  --function create_escrow \
  --args $AGENT_ADDRESS $AGENT_ID "Service description" 1000000000 100 \
  --gas-budget 10000000
```

## Common Commands

### Check Active Environment

```bash
sui client active-env
```

### Switch Networks

```bash
# Testnet
sui client switch --env testnet

# Mainnet
sui client switch --env mainnet

# Custom RPC
sui client new-env --alias custom --rpc https://your-rpc-url
```

### View Objects You Own

```bash
sui client objects
```

### Get Object Details

```bash
sui client object <OBJECT_ID>
```

### View Transaction

```bash
sui client tx-block <TX_DIGEST>
```

## TypeScript SDK Usage (Coming Soon)

```typescript
import { SuiAgentsClient } from '@suiagents/sdk';

const client = new SuiAgentsClient({
  network: 'testnet',
  packageId: '0x...'
});

// Register agent
const agent = await client.registerAgent({
  name: 'Bobby',
  metadataUri: 'ipfs://QmHash...'
});

// Submit feedback
await client.submitFeedback({
  agentId: agent.id,
  rating: 5,
  comment: 'Excellent service!',
  taskReference: 'audit-2026-02-10'
});

// Create escrow
const escrow = await client.createEscrow({
  agent: '0x...',
  agentId: agent.id,
  amount: 1_000_000_000, // 1 SUI
  description: 'Smart contract audit',
  timeoutEpochs: 100
});
```

## Troubleshooting

### "sui: command not found"

Install Sui CLI:
```bash
cargo install --locked --git https://github.com/MystenLabs/sui.git --branch main sui
```

### "Insufficient gas"

Request more testnet SUI:
```bash
sui client faucet
```

### "Package not found"

Make sure you're using the correct Package ID and network.

### Build Errors

Try cleaning and rebuilding:
```bash
rm -rf build/
sui move build
```

## Next Steps

1. **Read the docs**: Check out [README.md](README.md) for detailed documentation
2. **Explore examples**: See `examples/` directory (coming soon)
3. **Join the community**: [Discord](#) | [Twitter](#) | [GitHub Discussions](#)
4. **Build on SuiAgents**: Integration guide in the works

## Useful Links

- **Sui Documentation**: https://docs.sui.io
- **Sui Explorer (Testnet)**: https://suiscan.xyz/testnet
- **SuiAgents GitHub**: https://github.com/bigguybobby/suiagents
- **ERC-8004 (Ethereum)**: https://eips.ethereum.org/EIPS/eip-8004

## Support

- **Issues**: [GitHub Issues](https://github.com/bigguybobby/suiagents/issues)
- **Questions**: [GitHub Discussions](https://github.com/bigguybobby/suiagents/discussions)
- **Security**: security@suiagents.dev

---

**Happy building! 🌊**
