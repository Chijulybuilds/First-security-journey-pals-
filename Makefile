# Used to automate project interactions

-include .env

.PHONY: test deploy-sepolia deploy-mainnet deploy-zksync send-tx-sepolia send-tx-mainnet send-tx-zksync withdraw-fund-sepolia withdraw-fund-mainnet withdraw-fund-zksync

install:
	forge install smartcontractkit/chainlink-brownie-contracts@0.6.1 && forge install Cyfrin/foundry-devops@0.4.0

test:
	forge test -vvv && forge test -vvv --fork-url ${SEPOLIA_URL} && forge test -vvv --fork-url ${MAINNET_URL}

deploy-sepolia:
	forge script script/DeployFundMe.s.sol --rpc-url ${SEPOLIA_URL} --account ${KEY_NAME} --broadcast 

deploy-mainnet:
	forge script script/DeployFundMe.s.sol --rpc-url ${MAINNET_URL} --account ${KEY_NAME} --broadcast

deploy-zksync:
	forge script script/DeployFundMe.s.sol --rpc-url ${ZKSYNC_URL} --private-key ${PRIVATE_KEY} --broadcast 

send-tx-sepolia:
	forge script script/Interactions.s.sol:FundFundMe --rpc-url ${SEPOLIA_URL} --account ${KEY_NAME} --broadcast --verify --etherscan-api-key ${ETHERSCAN_API_KEY} -vvv

send-tx-mainnet:
	forge script script/Interactions.s.sol:FundFundMe --rpc-url ${MAINNET_URL} --account ${KEY_NAME} --broadcast --verify --etherscan-api-key ${ETHERSCAN_API_KEY} -vvv

send-tx-zksync:
	forge script script/Interactions.s.sol:FundFundMe --rpc-url ${ZKSYNC_URL} --account ${KEY_NAME} --broadcast --verify --etherscan-api-key ${ETHERSCAN_API_KEY} -vvv

withdraw-fund-sepolia:
	forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url ${SEPOLIA_URL} --account ${KEY_NAME} --broadcast --verify --etherscan-api-key ${ETHERSCAN_API_KEY} -vvv

withdraw-fund-mainnet:
	forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url ${MAINNET_URL} --account ${KEY_NAME} --broadcast --verify --etherscan-api-key ${ETHERSCAN_API_KEY} -vvv

withdraw-fund-zksync:
	forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url ${ZKSYNC_URL} --account ${KEY_NAME} --broadcast --verify --etherscan-api-key ${ETHERSCAN_API_KEY} -vvv

