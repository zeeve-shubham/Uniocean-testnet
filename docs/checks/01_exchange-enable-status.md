# Checks we need to perform before starting the v170 testnet

So we need to check if the trading is enabled or not. If it is enabled then we can start the testnet. If it is not enabled then we need to enable it before starting the testnet.

```bash
# Login to the node
sudo docker exec -it unioceannode1 bash

./unioceand query exchange exchange-status

# If either spot/derivatives is disabled, submit proposal to enable both
./unioceand tx exchange update-exchange-enable-status \
	--enable-spot=true \
	--enable-derivatives=true \
	--title "Enable exchange trading after v170 start" \
	--summary "Enable spot and derivatives trading so testnet trading is active after v170." \
	--deposit 100000oceanx \
	--from val-key1 \
	--keyring-backend file \
	--chain-id uniocean_684-1 \
	--gas=auto \
	--gas-adjustment=1.5 \
	--gas-prices=200000000000oceanx \
	-y


./unioceand query gov proposals 
./unioceand query gov proposal 4
./unioceand query gov votes 4

sudo docker exec -it unioceannode1 bash

# ./unioceand tx gov deposit 4 10000000oceanx \
#     --from val-key1 \
#     --chain-id uniocean_684-1 \
#     --keyring-backend file \
#     --gas=auto \
#     --gas-adjustment=1.5 \
#     --gas-prices=200000000000oceanx \
#     -y

./unioceand tx gov vote 4 yes \
	--from val-key1 \
	--chain-id uniocean_684-1 \
	--keyring-backend file \
	--gas=auto \
	--gas-adjustment=1.5 \
	--gas-prices=200000000000oceanx \
	-y

sudo docker exec -it unioceannode2 bash
./unioceand tx gov vote 4 yes \
	--from val-key2 \
	--chain-id uniocean_684-1 \
	--keyring-backend file \
	--gas=auto \
	--gas-adjustment=1.5 \
	--gas-prices=200000000000oceanx \
	-y

sudo docker exec -it unioceannode3 bash
./unioceand tx gov vote 4 yes \
	--from val-key3 \
	--chain-id uniocean_684-1 \
	--keyring-backend file \
	--gas=auto \
	--gas-adjustment=1.5 \
	--gas-prices=200000000000oceanx \
	-y

sudo docker exec -it unioceannode4 bash
./unioceand tx gov vote 4 yes \
	--from val-key4 \
	--chain-id uniocean_684-1 \
	--keyring-backend file \
	--gas=auto \
	--gas-adjustment=1.5 \
	--gas-prices=200000000000oceanx \
	-y

    
# verify again
./unioceand query exchange exchange-status

```
