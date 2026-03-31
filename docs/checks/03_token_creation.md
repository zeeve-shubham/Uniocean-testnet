# Token Creation

we need extra token in our testnet to test different scenarios, in our different markets, so we will create some tokens using token factory module, and then we will use these tokens in our testnet.

```bash
./unioceand tx tokenfactory create-denom aphoton "PHOTON" PHOTON 18 \
    --allow-admin-burn=true \
    --from val-key1 \
    --keyring-backend file \
    --chain-id uniocean_684-1 \
    --gas=auto \
    --gas-adjustment=1.5 \
    --gas-prices=200000000oceanx \
    -y
```

After creating the token, we can check the balance of the token in our account with

```bash
./unioceand keys list --keyring-backend file

./unioceand q tokenfactory params 

./unioceand q tokenfactory denom-authority-metadata "factory/oceanx1fj4y4hjysv4k90pjccvgpj7cwhv6zvv9xctxrx/aphoton"

```

Now we can mint some tokens to our account with

```bash
./unioceand keys list --keyring-backend test

export DENOM="factory/oceanx1fj4y4hjysv4k90pjccvgpj7cwhv6zvv9xctxrx/aphoton"
./unioceand tx tokenfactory mint "10000000000000000000000$DENOM" oceanx16vsmkpsr5h5p5n0mmzraenxvkm7ypmjkys42kv \
    --from val-key1 \
    --keyring-backend file \
    --chain-id uniocean_684-1 \
    --gas=auto \
    --gas-adjustment=1.5 \
    --gas-prices=200000000oceanx \
    -y
```

After minting the tokens, we can check the balance of the tokens in our account with

```bash
./unioceand q bank balances oceanx16vsmkpsr5h5p5n0mmzraenxvkm7ypmjkys42kv
```
