# Liquid Staking Protocol

A minimal liquid staking protocol built using Solidity (Foundry) and React.

---

## Features

* Stake ETH → receive LST tokens
* Add rewards → increases LST value
* Unstake → get more ETH based on rewards
* Upgradeable contract (UUPS Proxy)

---

## Tech Stack

* Solidity (0.8.20)
* Foundry
* React + Ethers.js
* MetaMask

---

## How It Works

* Users stake ETH and receive LST
* Rewards increase total pooled ETH
* Exchange rate increases over time
* On unstake, users receive more ETH

---

## Project Structure

```text
src/          → Smart contracts
test/         → Foundry tests
script/       → Deployment scripts
frontend/     → React app
frontend/.env.example → Environment variables template
```

---

## Run Locally

### Backend

```bash
forge build
forge test

forge script src/script/DeployLiquidStaking.s.sol \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY

```

### Frontend

```bash
cd frontend
npm install
npm run dev
```

---

## Environment Variables

## Backend Setup

Create a `.env` file in the root directory for deployment:

```env
PRIVATE_KEY=your_private_key
RPC_URL=your_rpc_url
ETHERSCAN_API_KEY=your_etherscan_api_key

Create `frontend/.env` locally:

```env
VITE_STAKING_ADDRESS=your_proxy_address
VITE_LST_ADDRESS=your_token_address
```

---

## Deployment

Deployed on Sepolia Testnet.

Staking Contract: 0x...
LST Token: 0x...

---

## Notes

* OnlyOwner can add rewards
* Minimum stake: 0.001 ETH
* No lock-in period

---

## Author

Group 12
Akshat Sharma(23UCS526)
Divyansh Garg(23UCS573)
