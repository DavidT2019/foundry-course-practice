# Load environment variables
-include .env
export

# Config
RPC_URL_LOCAL = http://127.0.0.1:8545
RPC_URL_TESTNET = $(SEPOLIA_RPC_URL)
SEPOLIA_VERIFICATION = $(VERIFICATION)
LOCAL_VERIFICATION = $(NO_VERIFICATION)

# Prevent file name conflicts
.PHONY: all build test clean fmt anvil deploy-local deploy-testnet coverage

all: build test

# Build contracts
build:
	forge build

# Run tests (verbose)
test:
	forge test -vvv

# Gas report
gas:
	forge test --gas-report

# Code formatting
fmt:
	forge fmt

# Clean artifacts
clean:
	forge clean

# Start local blockchain
anvil:
	anvil

# Select the right network for deployment
NETWORK ?= local

ifeq ($(NETWORK), local)
	RPC_URL = $(RPC_URL_LOCAL)
	DEPLOY_KEY = $(ANVIL_PRIVATE_KEY)
	VERIFY = $(LOCAL_VERIFICATION)
else ifeq ($(NETWORK), testnet)
	RPC_URL = $(SEPOLIA_RPC_URL)
	DEPLOY_KEY = $(SEPOLIA_PRIVATE_KEY)
	VERIFY = $(SEPOLIA_VERIFICATION)
endif

# Deploy to Sepolia testnet
deploy:
	forge script $(SCRIPT):$(CONTRACT) \
	--rpc-url $(RPC_URL) \
	--private-key $(DEPLOY_KEY) \
	--broadcast \
	$(VERIFY) \
	-vvv


# -include .env

# build:; forge build

# deploy-sepolia:
# 	forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv