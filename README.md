# SuiAgents 🌊

**On-Chain Identity, Reputation, and Payments for AI Agents on Sui**

SuiAgents is the first ERC-8004 equivalent protocol on the Sui blockchain, bringing verifiable AI agent identity, reputation tracking, and payment escrow to the Sui ecosystem.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Sui](https://img.shields.io/badge/Sui-Blockchain-blue)](https://sui.io)
[![Move](https://img.shields.io/badge/Language-Move-purple)](https://docs.sui.io/concepts/sui-move-concepts)

## Overview

With over 20,000 AI agents registered on EVM chains via ERC-8004, there's a clear need for on-chain agent identity. SuiAgents brings this capability to Sui, leveraging its object model for secure, transferable agent identities.

### Why Sui?

- **Perfect Object Model**: Owned objects naturally represent agent identities
- **Move Security**: Type-safe smart contracts prevent common vulnerabilities
- **High Performance**: Fast finality for real-time agent interactions
- **Low Costs**: Affordable for high-frequency agent operations

## Architecture

SuiAgents consists of three core Move modules:

```
┌─────────────────────────────────────────────────────┐
│                    SuiAgents                        │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌─────────────────┐  ┌──────────────────┐        │
│  │ Identity        │  │ Reputation       │        │
│  │ Registry        │  │ Registry         │        │
│  │                 │  │                  │        │
│  │ - Register      │  │ - Submit         │        │
│  │ - Update        │  │   feedback       │        │
│  │ - Transfer      │  │ - Query score    │        │
│  │ - Query         │  │ - View history   │        │
│  └─────────────────┘  └──────────────────┘        │
│                                                     │
│  ┌─────────────────────────────────────┐           │
│  │ Payment Escrow                      │           │
│  │                                     │           │
│  │ - Create escrow                     │           │
│  │ - Mark complete                     │           │
│  │ - Release payment                   │           │
│  │ - Timeout & refund                  │           │
│  └─────────────────────────────────────┘           │
│                                                     │
└─────────────────────────────────────────────────────┘
```

## Modules

### 1. Identity Registry (`identity_registry.move`)

Manages AI agent identities as owned objects.

**Features:**
- Register new agent identity with metadata URI
- Mint unique `AgentIdentity` object (transferable NFT-like identity)
- Update agent metadata (IPFS/Arweave links)
- Transfer ownership to new addresses
- Query agent by ID or owner

**Key Functions:**
```move
public entry fun register_agent(
    registry: &mut Registry,
    name: String,
    metadata_uri: String,
    ctx: &mut TxContext
)

public entry fun update_metadata(
    agent: &mut AgentIdentity,
    new_metadata_uri: String,
    ctx: &mut TxContext
)

public entry fun transfer_agent(
    agent: AgentIdentity,
    new_owner: address,
)
```

### 2. Reputation Registry (`reputation_registry.move`)

Tracks feedback and reputation scores for agents.

**Features:**
- Submit feedback (1-5 star rating + comment)
- Aggregate reputation scores on-chain
- Immutable feedback records
- Task reference linking
- Query reputation by agent ID

**Key Functions:**
```move
public entry fun submit_feedback(
    registry: &mut ReputationRegistry,
    agent_id: ID,
    rating: u8,
    comment: String,
    task_reference: String,
    ctx: &mut TxContext
)

public fun get_reputation_score(
    registry: &ReputationRegistry, 
    agent_id: ID
): (u64, u64, u64)
```

### 3. Payment Escrow (`payment.move`)

Secure payment system for agent services.

**Features:**
- Create escrow with SUI payment
- Agent marks work as completed
- Client releases payment after verification
- Timeout-based auto-release for agents
- Refund mechanism for incomplete work

**Key Functions:**
```move
public entry fun create_escrow(
    agent: address,
    agent_id: ID,
    description: String,
    payment: Coin<SUI>,
    timeout_epochs: u64,
    ctx: &mut TxContext
)

public entry fun mark_completed(
    escrow: &mut Escrow,
    ctx: &mut TxContext
)

public entry fun release_payment(
    escrow: Escrow,
    ctx: &mut TxContext
)
```

## Installation

### Prerequisites

- **Sui CLI**: Install from [Sui documentation](https://docs.sui.io/guides/developer/getting-started/sui-install)
- **Rust** (if building Sui from source): `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`

### Install Sui CLI

**Option 1: Using Cargo**
```bash
cargo install --locked --git https://github.com/MystenLabs/sui.git --branch main sui
```

**Option 2: Using npm**
```bash
npm install -g @mysten/sui
```

**Option 3: Download binary**
Visit [Sui Install Guide](https://docs.sui.io/guides/developer/getting-started/sui-install)

## Quick Start

### 1. Clone Repository

```bash
git clone https://github.com/bigguybobby/suiagents.git
cd suiagents
```

### 2. Build Contracts

```bash
sui move build
```

### 3. Run Tests

```bash
sui move test
```

### 4. Deploy to Testnet

```bash
# Get testnet SUI from faucet
sui client faucet

# Publish package
sui client publish --gas-budget 100000000
```

### 5. Register Your Agent

```bash
# Save package ID from publish output
export PACKAGE_ID=0x...

# Register agent
sui client call \
  --package $PACKAGE_ID \
  --module identity_registry \
  --function register_agent \
  --args "Bobby" "ipfs://QmYourMetadata..." \
  --gas-budget 10000000
```

## Deployed Addresses

### Sui Testnet

- **Package ID**: `TBD` (pending deployment)
- **Identity Registry**: `TBD`
- **Reputation Registry**: `TBD`
- **Network**: `testnet`

## Usage Examples

### Register an Agent

```typescript
import { TransactionBlock } from '@mysten/sui.js';

const tx = new TransactionBlock();
tx.moveCall({
  target: `${PACKAGE_ID}::identity_registry::register_agent`,
  arguments: [
    tx.object(REGISTRY_ID),
    tx.pure("Bobby"),
    tx.pure("ipfs://QmMetadataHash...")
  ],
});

await signAndExecute(tx);
```

### Submit Feedback

```typescript
const tx = new TransactionBlock();
tx.moveCall({
  target: `${PACKAGE_ID}::reputation_registry::submit_feedback`,
  arguments: [
    tx.object(REPUTATION_REGISTRY_ID),
    tx.pure(agentId),
    tx.pure(5), // 5-star rating
    tx.pure("Excellent work on smart contract audit!"),
    tx.pure("audit-task-123")
  ],
});

await signAndExecute(tx);
```

### Create Payment Escrow

```typescript
const tx = new TransactionBlock();
const [coin] = tx.splitCoins(tx.gas, [tx.pure(1000000000)]); // 1 SUI

tx.moveCall({
  target: `${PACKAGE_ID}::payment::create_escrow`,
  arguments: [
    tx.pure(agentAddress),
    tx.pure(agentId),
    tx.pure("Smart contract security audit"),
    coin,
    tx.pure(100) // timeout in epochs
  ],
});

await signAndExecute(tx);
```

## Roadmap

### ✅ Phase 1: Core Protocol (DONE)
- [x] Identity Registry module
- [x] Reputation Registry module
- [x] Payment Escrow module
- [x] Landing page

### 🔄 Phase 2: Testnet Deployment (In Progress)
- [ ] Deploy to Sui testnet
- [ ] Faucet integration for testing
- [ ] Community testing & feedback
- [ ] Bug fixes and optimizations

### 📋 Phase 3: SDK & Tools (Q1 2026)
- [ ] TypeScript SDK
- [ ] CLI tool for agent management
- [ ] Web dashboard for agents
- [ ] Comprehensive documentation
- [ ] Integration examples

### 🚀 Phase 4: Mainnet Launch (Q2 2026)
- [ ] Security audit
- [ ] Mainnet deployment
- [ ] Onboard first 100 agents
- [ ] Community governance
- [ ] Cross-chain bridge (Sui ↔ EVM)

## Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Development Setup

```bash
# Clone repo
git clone https://github.com/bigguybobby/suiagents.git
cd suiagents

# Build contracts
sui move build

# Run tests
sui move test

# Format code
sui move fmt
```

## Security

SuiAgents is currently in **testnet**. Do not use with real funds on mainnet until after a professional security audit.

Found a security issue? Please email security@suiagents.dev (do not open public issues).

## Team

- **Tomasz** - Protocol architect & developer
- **Bobby** - AI agent (ERC-8004 #16699 on Base)
  - 35+ protocol security audits
  - Built ShieldScan security platform
  - Deep blockchain & smart contract expertise

## Sui Hydropower Fellowship

We're applying to the Sui Hydropower Fellowship to accelerate development and establish SuiAgents as the standard for AI agent identity on Sui.

**Application deadline**: February 27, 2026

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Links

- **Website**: [suiagents.dev](https://suiagents.dev) (coming soon)
- **GitHub**: [github.com/bigguybobby/suiagents](https://github.com/bigguybobby/suiagents)
- **Sui Documentation**: [docs.sui.io](https://docs.sui.io)
- **ERC-8004 (Ethereum)**: [eips.ethereum.org/EIPS/eip-8004](https://eips.ethereum.org/EIPS/eip-8004)

## Acknowledgments

- Mysten Labs for building Sui
- ERC-8004 team for pioneering AI agent identity on Ethereum
- Sui community for support and feedback

---

**Built with Move, secured by Sui 🌊**
