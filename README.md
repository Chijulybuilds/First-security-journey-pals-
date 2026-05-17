# FundMe (Foundry)

A Foundry smart contract project where users fund a contract in ETH only if the value is at least `$5` (using Chainlink price feeds), and only the owner can withdraw.

## Features

- Minimum funding check using USD conversion (`MINIMUM_USD = 5e18`)
- Chainlink ETH/USD feed integration
- Multi-network helper config (Sepolia, Mainnet, zkSync, Anvil)
- Deployment script + interaction scripts
- Unit and integration tests
- Makefile commands for deploy/fund/withdraw flows

## How to Contribute

### 1. Fork the Repository

- Go to [https://github.com/Chijulybuilds/First-security-journey-pals-](https://github.com/Chijulybuilds/First-security-journey-pals-)
- Click the **"Fork"** button in the top-right corner
- This creates a copy of the repo in your GitHub account

### 2. Clone Your Fork

```bash
git clone https://github.com/<YOUR-USERNAME>/First-security-journey-pals-.git
cd First-security-journey-pals-
```

Replace `<YOUR-USERNAME>` with your GitHub username.

### 3. Create a Branch

```bash
git checkout -b feature/your-feature-name
```

Use a descriptive name for your branch (e.g., `feature/fix-price-feed`, `feature/add-tests`).

### 4. Make Your Changes

Edit the code and make your improvements.

### 5. Commit and Push

```bash
git add .
git commit -m "Description of your changes"
git push origin feature/your-feature-name
```

### 6. Create a Pull Request

- Go to the original repository
- Click **"New Pull Request"**
- Select your branch and submit
- Wait for review and feedback

## Current Project Structure

```txt
.
+-- src/
�   +-- FundMe.sol
�   +-- PriceConvert.sol
+-- script/
�   +-- DeployFundMe.s.sol
�   +-- HelperConfig.s.sol
�   +-- Interactions.s.sol
+-- test/
�   +-- unit/
�   �   +-- FundMetest.t.sol
�   +-- integration/
�       +-- FundMeInt.t.sol
+-- broadcast/
+-- foundry.toml
+-- Makefile
+-- .env
```

## Install Dependencies

```bash
forge install smartcontractkit/chainlink-brownie-contracts
forge install Cyfrin/foundry-devops
```

## Foundry Config Notes

`foundry.toml` includes:

- Chainlink remapping
- Gas report contracts
- Filesystem permission to read broadcast artifacts:

```toml
fs_permissions = [{ access = "read", path = "./broadcast" }]
```

This is required for `DevOpsTools.get_most_recent_deployment(...)` in interaction scripts.

## Environment Variables (`.env`)

Use variables like:

```bash
SEPOLIA_URL=<rpc_url>
MAINNET_URL=<rpc_url>
ZKSYNC_URL=<rpc_url>
ETHERSCAN_API_KEY=<key>
KEY_NAME=<foundry_keystore_account_name>
SEND_VALUE_WEI=<default_fund_amount_in_wei>
```

Example `SEND_VALUE_WEI` values:

- `10000000000000000` = `0.01 ETH`
- `20000000000000000` = `0.02 ETH`

## Build and Test

```bash
forge build
forge test
forge test --gas-report
```

## Deploy

### Sepolia

```bash
make deploy-sepolia
```

### Mainnet

```bash
make deploy-mainnet
```

### zkSync Mainnet

```bash
make deploy-zksync
```

## Fund and Withdraw Using Scripts

Interaction scripts are in `script/Interactions.s.sol`:

- `FundFundMe` funds the most recently deployed `FundMe`
- `WithdrawFundMe` withdraws from the most recently deployed `FundMe`

### Fund on Sepolia (default from `.env`)

```bash
make send-tx-sepolia
```

### Override fund amount from CLI

Use a **make variable override**:

```bash
make SEND_VALUE_WEI=20000000000000000 send-tx-sepolia
```

This sends `0.02 ETH`.

You can do the same for other networks:

```bash
make SEND_VALUE_WEI=10000000000000000 send-tx-mainnet
make SEND_VALUE_WEI=10000000000000000 send-tx-zksync
```

### Withdraw on Sepolia

```bash
make withdraw-fund-sepolia
```

Also available:

```bash
make withdraw-fund-mainnet
make withdraw-fund-zksync
```

## Direct `cast` Interaction (Optional)

If you want to interact without scripts:

```bash
cast send <FUNDME_ADDRESS> "fund()" --value 0.01ether --rpc-url $SEPOLIA_URL --account $KEY_NAME
cast send <FUNDME_ADDRESS> "withdraw()" --rpc-url $SEPOLIA_URL --account $KEY_NAME
```

## Common Issues

### `vm.readDir: ... broadcast is not allowed`

Add this to `foundry.toml`:

```toml
fs_permissions = [{ access = "read", path = "./broadcast" }]
```

### Funding reverts with `MinimumofFiveUSD`

Increase `SEND_VALUE_WEI` or `--value` so it is above the contract minimum.

### `make` value not overriding `.env`

Use make variable override syntax:

```bash
make SEND_VALUE_WEI=<value> send-tx-sepolia
```

## Security

- Do not commit private keys or passwords.
- Prefer keystore accounts over raw private keys.
- Rotate credentials if they were ever exposed.
