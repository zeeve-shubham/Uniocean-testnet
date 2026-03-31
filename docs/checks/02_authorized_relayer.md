# Authorized Relayer

```bash
sudo docker ps

sudo docker logs price-feeder -f --tail 100

sudo docker exec -it unioceannode1 bash

./unioceand q oracle params

```

```bash
cat > relayer_addition_proposal.json <<EOF
{
  "messages": [
    {
      "@type": "/oracle.v1.MsgUpdateAuthorizedRelayers",
      "authority": "oceanx10d07y265gmmuvt4z0w9aw880jnsr700jznxlx6",
      "add_relayers": ["oceanx16vsmkpsr5h5p5n0mmzraenxvkm7ypmjkys42kv"],    
      "remove_relayers": []
    }
  ],
  "metadata": "",
  "deposit": "10000000oceanx",
  "title": "Authorize oracle relayer",
  "summary": "Bootstrap oracle authorized relayer for testing node.",
  "expedited": false
}
EOF
```

Then submit the proposal with

```shell
./unioceand tx gov submit-proposal relayer_addition_proposal.json \
    --from val-key1 \
    --keyring-backend file \
    --chain-id uniocean_684-1 \
    --gas=auto \
    --gas-adjustment=1.5 \
    --gas-prices=200000000000oceanx \
    -y
```

After the proposal is submitted, we can check the status of the proposal and submit vote with

```shell

sudo docker exec -it unioceannode1 bash

./unioceand query gov proposals

PROPOSAL_ID=$(./unioceand query gov proposals --proposal-status voting-period --output json | jq -r '.proposals[-1].id')
echo "Proposal ID: $PROPOSAL_ID"

./unioceand tx gov vote 5 yes \
 --from val-key1 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode2 bash

./unioceand tx gov vote 5 yes \
 --from val-key2 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode3 bash

./unioceand tx gov vote 5 yes \
 --from val-key3 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode4 bash

./unioceand tx gov vote 5 yes \
 --from val-key4 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y
```

to check the tally of the votes we can run

```shell
./unioceand query gov tally 5

./unioceand q gov votes 5

./unioceand q oracle params
```

Now we can restart the price feeder to see if the relayer is working fine with the new authorized relayer

```bash
sudo docker compose restart price-feeder
sudo docker logs price-feeder -f --tail 100
```

check balance of the relayer

```bash
./unioceand q bank balances oceanx16vsmkpsr5h5p5n0mmzraenxvkm7ypmjkys42kv
```
