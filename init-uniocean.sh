#!/bin/bash

set -e
set -x

# ===== Config Variables =====
KEY="val-key"
CHAINID="uniocean_684-1"
MONIKER_PREFIX="uniocean-node"
KEYRING="file"
KEYALGO="eth_secp256k1"
NUM_NODES=4
SCRIPT_DIR=$(pwd)
GENTX_AMOUNT="250000000000000000000000oceanx" # 250k tokens per validator

# Gas configuration
ETH_MIN_GAS_PRICE="100000000" # 0.1 Gwei in oceanx
GENTX_GAS_LIMIT="200000"
GENTX_FEE=$((ETH_MIN_GAS_PRICE * GENTX_GAS_LIMIT)) # Dynamic fee calculation

# Validator IP addresses
NODE_IPS=(
	"unioceannode1" # Node 1
	"unioceannode2" # Node 2
	"unioceannode3" # Node 3
	"unioceannode4" # Node 4
)

# Token distribution targeting exactly 100,000,000,000,000,000,000,000,000 oceanx (100M total supply)

INITIAL_BALANCES=(
	"25000000000000000000000000oceanx,25000000000000000000000000aphoton" # Validator 1: 25M oceanx
	"25000000000000000000000000oceanx,25000000000000000000000000aphoton" # Validator 2: 25M oceanx
	"25000000000000000000000000oceanx,25000000000000000000000000aphoton" # Validator 3: 25M oceanx
	"25000000000000000000000000oceanx,25000000000000000000000000aphoton" # Validator 4: 25M oceanx
)

# ===== Dependency Check =====
command -v jq >/dev/null 2>&1 || {
	echo >&2 "jq is not installed. Please install jq."
	exit 1
}

# ===== Clean up old node directories =====
for ((i = 1; i <= NUM_NODES; i++)); do
	rm -rf "$SCRIPT_DIR/${MONIKER_PREFIX}${i}"
done

# ===== Init All Nodes =====
for ((i = 1; i <= NUM_NODES; i++)); do
	NODE_HOME="$SCRIPT_DIR/${MONIKER_PREFIX}${i}"
	unioceand init "${MONIKER_PREFIX}${i}" --chain-id "$CHAINID" --home "$NODE_HOME" --overwrite
done

FIRST_NODE_HOME="$SCRIPT_DIR/${MONIKER_PREFIX}1"

# ===== Modify genesis.json =====
GENESIS_FILE="$FIRST_NODE_HOME/config/genesis.json"
TMP_GENESIS="$FIRST_NODE_HOME/config/tmp_genesis.json"

jq --arg eth_min_gas "${ETH_MIN_GAS_PRICE}.000000000000000000" '
  .app_state.staking.params.bond_denom = "oceanx" |
  .app_state.crisis.constant_fee.denom = "oceanx" |
  .app_state.gov.deposit_params.min_deposit[0].denom = "oceanx" |
  .app_state.mint.params.mint_denom = "oceanx" |
  .app_state.evm.params.evm_denom = "oceanx" |
  .app_state.evm.params.chain_config.shanghai_time = "0" |
  .app_state.evm.params.chain_config.prague_time = "0" |
  .app_state.evm.params.chain_config.cancun_time = "0" |
  .app_state.feemarket.params.min_gas_price = $eth_min_gas |
  .app_state.feemarket.params.min_gas_multiplier = "0.500000000000000000" |
  .consensus.params.block.max_gas = "150000000"
' "$GENESIS_FILE" >"$TMP_GENESIS" && mv "$TMP_GENESIS" "$GENESIS_FILE"

sed -i 's/stake/oceanx/g' "$GENESIS_FILE"

jq '
  .app_state.distribution.params.community_tax = "0.000000000000000000" |
  .app_state.distribution.params.base_proposer_reward = "1.000000000000000000" |
  .app_state.distribution.params.bonus_proposer_reward = "0.000000000000000000" |
  .app_state.distribution.params.withdraw_addr_enabled = true |
  .app_state.gov.params.max_deposit_period = "300s" |
  .app_state.gov.params.voting_period = "300s" |
  .app_state.gov.params.expedited_voting_period = "150s" |
  .app_state.gov.params.expedited_threshold = "0.667000000000000000" |
  .app_state.gov.params.quorum = "0.300000000000000000" |
  .app_state.gov.params.threshold = "0.500000000000000000" |
  .app_state.gov.params.veto_threshold = "0.334000000000000000" |
  .app_state.gov.params.min_deposit[0].amount = "10000" |
  .app_state.gov.params.expedited_min_deposit[0].amount = "100000" |
  .app_state.slashing.params.signed_blocks_window = "172800" |
  .app_state.slashing.params.min_signed_per_window = "0.500000000000000000" |
  .app_state.slashing.params.downtime_jail_duration = "600s" |
  .app_state.slashing.params.slash_fraction_double_sign = "0.010000000000000000" |
  .app_state.slashing.params.slash_fraction_downtime = "0.005000000000000000" |
  .app_state.exchange.is_spot_exchange_enabled = true |
  .app_state.exchange.is_derivatives_exchange_enabled = true |
  .app_state.staking.params.unbonding_time = "1814400s" |
  .app_state.staking.params.max_validators = 25 |
  .app_state.staking.params.max_entries = 3 |
  .app_state.staking.params.historical_entries = 10000
' "$GENESIS_FILE" >"$TMP_GENESIS" && mv "$TMP_GENESIS" "$GENESIS_FILE"

jq '
  .app_state.mint.params.mint_denom = "oceanx" |
  .app_state.mint.params.inflation_rate_change = "0.001000000000000000" |
  .app_state.mint.params.inflation_max = "0.006910000000000000" |
  .app_state.mint.params.inflation_min = "0.005910000000000000" |
  .app_state.mint.params.goal_bonded = "0.100000000000000000" |
  .app_state.mint.params.blocks_per_year = "31536000"
' "$GENESIS_FILE" >"$TMP_GENESIS" && mv "$TMP_GENESIS" "$GENESIS_FILE"

# ===== Disable empty blocks & set gas price =====
sed -i 's/create_empty_blocks = true/create_empty_blocks = false/' "$FIRST_NODE_HOME/config/config.toml"
sed -i 's/^timeout_commit *=.*/timeout_commit = "1s"/' "$FIRST_NODE_HOME/config/config.toml"
sed -i 's/^minimum-gas-prices *=.*/minimum-gas-prices = "0.00000000001oceanx"/' "$FIRST_NODE_HOME/config/app.toml"

# ===== Add validator keys and genesis accounts =====
for ((i = 1; i <= NUM_NODES; i++)); do
	NODE_HOME="$SCRIPT_DIR/${MONIKER_PREFIX}${i}"
	VAL_KEY_NAME="${KEY}${i}"

	mkdir -p "$NODE_HOME"
	unioceand keys add "$VAL_KEY_NAME" --keyring-backend "$KEYRING" --algo "$KEYALGO" --home "$NODE_HOME" --output json
	VAL_ADDRESS=$(unioceand keys show "$VAL_KEY_NAME" -a --keyring-backend "$KEYRING" --home "$NODE_HOME")

	# Use balance from array (array index is i-1)
	BALANCE="${INITIAL_BALANCES[$i - 1]}"
	unioceand genesis add-genesis-account "$VAL_ADDRESS" "$BALANCE" --home "$FIRST_NODE_HOME"
done

# ===== Distribute genesis to all nodes =====
for ((i = 2; i <= NUM_NODES; i++)); do
	cp "$FIRST_NODE_HOME/config/genesis.json" "$SCRIPT_DIR/${MONIKER_PREFIX}${i}/config/genesis.json"
done

# ===== Generate gentxs =====
for ((i = 1; i <= NUM_NODES; i++)); do
	NODE_HOME="$SCRIPT_DIR/${MONIKER_PREFIX}${i}"
	VAL_KEY_NAME="${KEY}${i}"
	unioceand genesis gentx "$VAL_KEY_NAME" "$GENTX_AMOUNT" --keyring-backend "$KEYRING" --home "$NODE_HOME" --chain-id "$CHAINID" --gas "$GENTX_GAS_LIMIT" --fees "${GENTX_FEE}oceanx" -y
done

# ===== Collect gentxs to node1 =====
mkdir -p "$FIRST_NODE_HOME/config/gentx"
for ((i = 2; i <= NUM_NODES; i++)); do
	cp "$SCRIPT_DIR/${MONIKER_PREFIX}${i}/config/gentx/"*.json "$FIRST_NODE_HOME/config/gentx/"
done

unioceand genesis collect-gentxs --home "$FIRST_NODE_HOME"
unioceand genesis validate --home "$FIRST_NODE_HOME"

# ===== Copy final genesis to all nodes =====
for ((i = 2; i <= NUM_NODES; i++)); do
	cp "$FIRST_NODE_HOME/config/genesis.json" "$SCRIPT_DIR/${MONIKER_PREFIX}${i}/config/genesis.json"
done

# ===== Configure config.toml & app.toml =====
for ((i = 1; i <= NUM_NODES; i++)); do
	NODE_HOME="$SCRIPT_DIR/${MONIKER_PREFIX}${i}"
	CONFIG_FILE="$NODE_HOME/config/config.toml"
	APP_FILE="$NODE_HOME/config/app.toml"

	# Get this node's IP address
	NODE_IP="${NODE_IPS[$i - 1]}"

	PORT_OFFSET=0
	P2P_PORT=$((26656 + PORT_OFFSET))
	RPC_PORT=$((26657 + PORT_OFFSET))

	sed -i.bak "s/^external_address *=.*/external_address = \"$NODE_IP:$P2P_PORT\"/" "$CONFIG_FILE"

	# Build persistent_peers
	PEERS=""
	for ((j = 1; j <= NUM_NODES; j++)); do
		if [ $j -ne $i ]; then
			PEER_ID=$(unioceand tendermint show-node-id --home "$SCRIPT_DIR/${MONIKER_PREFIX}${j}")
			PEER_IP="${NODE_IPS[$j - 1]}"
			PEER_PORT=26656
			PEERS+="$PEER_ID@$PEER_IP:$PEER_PORT,"
		fi
	done
	PEERS=${PEERS::-1}

	sed -i.bak "s/^persistent_peers *=.*/persistent_peers = \"$PEERS\"/" "$CONFIG_FILE"

	sed -i.bak 's/^timeout_commit *=.*/timeout_commit = "1s"/' "$CONFIG_FILE"

	sed -i.bak 's/^minimum-gas-prices *=.*/minimum-gas-prices = "0.00000000001oceanx"/' "$APP_FILE"
	sed -i.bak 's/^pruning *=.*/pruning = "nothing"/' "$APP_FILE"

	# sed -i.bak 's/^address *=.*/address = "0.0.0.0:8545"/' "$APP_FILE"
	sed -i.bak "s/^laddr *= \"tcp:\/\/127\.0\.0\.1:26657\"/laddr = \"tcp:\/\/0.0.0.0:$RPC_PORT\"/" "$CONFIG_FILE"
	sed -i.bak "s/^laddr *= \"tcp:\/\/127\.0\.0\.1:26656\"/laddr = \"tcp:\/\/0.0.0.0:$P2P_PORT\"/" "$CONFIG_FILE"

	# REST API
	sed -i.bak 's/^address *= "tcp:\/\/localhost:1317"/address = "tcp:\/\/0.0.0.0:1317"/' "$APP_FILE"
	sed -i.bak 's/^enable *= false/enable = true/' "$APP_FILE"

	# gRPC
	sed -i.bak 's/^address *= "localhost:9090"/address = "0.0.0.0:9090"/' "$APP_FILE"

	# EVM RPC
	sed -i.bak 's/^address *= "127.0.0.1:8545"/address = "0.0.0.0:8545"/' "$APP_FILE"
	# EVM WS
	sed -i.bak 's/^ws-address *= "127.0.0.1:8546"/ws-address = "0.0.0.0:8546"/' "$APP_FILE"

	# VersionDB
	sed -i.bak 's/^\[versiondb\]/[versiondb]/' "$APP_FILE"
	sed -i.bak 's/^enable = true/enable = false/' "$APP_FILE"

	# rm "$CONFIG_FILE.bak" "$APP_FILE.bak"
done
