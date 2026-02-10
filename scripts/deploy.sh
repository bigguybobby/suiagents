#!/bin/bash
# SuiAgents Deployment Script

set -e

echo "🌊 SuiAgents Deployment Script"
echo "================================"
echo ""

# Check if Sui CLI is installed
if ! command -v sui &> /dev/null; then
    echo "❌ Error: Sui CLI not found"
    echo "Install it with: cargo install --locked --git https://github.com/MystenLabs/sui.git --branch main sui"
    exit 1
fi

echo "✅ Sui CLI found: $(sui --version)"
echo ""

# Check active network
NETWORK=$(sui client active-env)
echo "📡 Active network: $NETWORK"
echo ""

# Build contracts
echo "🔨 Building Move contracts..."
sui move build
echo "✅ Build successful"
echo ""

# Run tests
echo "🧪 Running tests..."
sui move test
echo "✅ Tests passed"
echo ""

# Prompt for deployment
read -p "Deploy to $NETWORK? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled"
    exit 0
fi

# Check balance
echo "💰 Checking SUI balance..."
sui client gas
echo ""

# Deploy
echo "🚀 Deploying to $NETWORK..."
DEPLOY_OUTPUT=$(sui client publish --gas-budget 100000000 --json)

# Parse package ID
PACKAGE_ID=$(echo $DEPLOY_OUTPUT | jq -r '.objectChanges[] | select(.type == "published") | .packageId')

echo ""
echo "✅ Deployment successful!"
echo "================================"
echo "📦 Package ID: $PACKAGE_ID"
echo ""
echo "🔗 Explorer:"
if [ "$NETWORK" = "testnet" ]; then
    echo "https://suiscan.xyz/testnet/object/$PACKAGE_ID"
elif [ "$NETWORK" = "mainnet" ]; then
    echo "https://suiscan.xyz/mainnet/object/$PACKAGE_ID"
fi
echo ""
echo "Save this Package ID and update README.md!"
echo ""

# Save to file
echo "PACKAGE_ID=$PACKAGE_ID" > .env.deployment
echo "NETWORK=$NETWORK" >> .env.deployment
echo "DEPLOYED_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> .env.deployment

echo "✅ Deployment info saved to .env.deployment"
