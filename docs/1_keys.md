# Keys and Imports

So first in all nodes we will check if the keys are accurate or not

```bash
sudo docker exec -it unioceannode1 bash

./unioceand keys list --keyring-backend file

sudo docker exec -it unioceannode2 bash
sudo docker exec -it unioceannode3 bash
sudo docker exec -it unioceannode4 bash
```

Now we will check if the nodes are properly connected to each other or not
we will stop 2 nodes and check the status of the network

```bash
sudo docker stop unioceannode3
sudo docker stop unioceannode4

sudo docker logs unioceannode1 -f

sudo docker start unioceannode3
sudo docker start unioceannode4
```

Before adding the keys we will check with the current gov params

```bash
sudo docker exec -it unioceannode1 bash

./unioceand q gov params deposit
```

Now we will add the keys to the nodes

```bash
sudo docker exec -it unioceannode1 bash
./unioceand keys list --keyring-backend file

echo "exchange myself bonus harbor cram loop oil invite balance remove bleak plate camp illness memory resist garbage deer midnight stairs nasty spring during trumpet" | ./unioceand keys add user1 --recover --keyring-backend test
echo "hire oak major cute crisp argue flat subject rabbit ghost misery inject age grid gallery identify prize nature sadness flock end trust crumble valve" | ./unioceand keys add user2 --recover --keyring-backend test
echo "man boring gesture stable exact invest push boy find advance basket coil possible nature express pledge chef weird fossil glove history write castle soccer" | ./unioceand keys add user3 --recover --keyring-backend test
```

This 2 account already exist :

```bash
- address: oceanx1yw783hah7c4urnyuqcvtms0w6eej9qu3t7p8a2
  name: faucet
  pubkey: '{"@type":"/ethermint.crypto.v1.ethsecp256k1.PubKey","key":"AwSUveoSanksnGtN2rsfJ/Ui5vGEZmvUECwEhTXvYgN1"}'
  type: local
- address: oceanx1fj4y4hjysv4k90pjccvgpj7cwhv6zvv9xctxrx
  name: val-key1
  pubkey: '{"@type":"/ethermint.crypto.v1.ethsecp256k1.PubKey","key":"AihCz3d9lPfhSTCAZWeQODUG70Jh9d6lQDQt9qR6hHep"}'
  type: local
```

```bash
./unioceand q bank balances oceanx1yw783hah7c4urnyuqcvtms0w6eej9qu3t7p8a2 --keyring-backend test
./unioceand q bank balances oceanx1fj4y4hjysv4k90pjccvgpj7cwhv6zvv9xctxrx --keyring-backend test
./unioceand q bank balances oceanx16vsmkpsr5h5p5n0mmzraenxvkm7ypmjkys42kv --keyring-backend test
./unioceand q bank balances oceanx1wgta3f80n6c5tf5k32na6qzer836yql4wtw49w --keyring-backend test
./unioceand q bank balances oceanx1xtf7fcz8k7ynhzefz4m6ck3sx6tu7tsfv6d8ju --keyring-backend test
```

25000 000000000000000000oceanx = 25000 OCN

```bash
./unioceand tx bank multi-send val-key1 oceanx16vsmkpsr5h5p5n0mmzraenxvkm7ypmjkys42kv oceanx1wgta3f80n6c5tf5k32na6qzer836yql4wtw49w oceanx1xtf7fcz8k7ynhzefz4m6ck3sx6tu7tsfv6d8ju  25000000000000000000000oceanx \
	--keyring-backend file \
	--gas=auto \
	--gas-adjustment=1.5 \
	--gas-prices=200000000000oceanx \
	--chain-id uniocean_684-1 \
	-y
```