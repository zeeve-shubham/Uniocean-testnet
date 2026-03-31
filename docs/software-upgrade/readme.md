# Steps to Upgrade Software

log in to unioceannode1

```bash
sudo docker exec -it unioceannode1 bash
```

let's create a proposal json

./unioceand q auth module-account gov

```bash
cat > software-upgrade-proposal.json <<EOF
{
  "messages": [
    {
      "@type": "/cosmos.upgrade.v1beta1.MsgSoftwareUpgrade",
      "authority": "oceanx10d07y265gmmuvt4z0w9aw880jnsr700jznxlx6",
      "plan": {
        "name": "v170",
        "height": "4925784",
        "info": "upgrade to v170"
      }
    }
  ],
  "metadata": "ipfs://QmUod5N2n3suNQHURKEvYFEY26UMgBKxX9ASCCRperRA6T",
  "deposit": "50000000oceanx",
  "title": "Software Upgrade v170",
  "summary": "This proposal aims to upgrade the network to version v170.",
  "expedited": false
}
EOF
```

Then submit the proposal with

```shell
./unioceand tx gov submit-proposal software-upgrade-proposal.json \
    --from val-key1 \
    --keyring-backend file \
    --chain-id uniocean_684-1 \
    --gas=auto \
    --gas-adjustment=1.5 \
    --gas-prices=200000000000oceanx \
    -y
```

Query the gov proposals to get the proposal id

```bash
./unioceand query gov proposals
```

After the proposal is submitted, we can check the status of the proposal and submit vote with

```shell

sudo docker exec -it unioceannode1 bash

./unioceand tx gov vote 3 yes \
 --from val-key1 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode2 bash

./unioceand tx gov vote 3 yes \
 --from val-key2 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode3 bash

./unioceand tx gov vote 3 yes \
 --from val-key3 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode4 bash

./unioceand tx gov vote 3 yes \
 --from val-key4 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y
```

We can check proposal related details with these commands

```bash
./unioceand query gov proposal 3

./unioceand query gov votes 3
```

After the voting period ends, if the proposal is passed, the upgrade will be scheduled at the specified height. Validators and node operators should prepare for the upgrade by updating their software to the new version before the scheduled upgrade height.
