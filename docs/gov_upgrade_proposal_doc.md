# Gov proposal for upgrade

to get the gov addr `./unioceand q auth module-account gov`

```shell
cat > proposal.json <<EOF
{
    "messages": [
        {
            "@type": "/cosmos.gov.v1.MsgUpdateParams",
            "authority": "oceanx10d07y265gmmuvt4z0w9aw880jnsr700jznxlx6",
            "params": {
                "min_deposit": [
                    {
                        "denom": "oceanx",
                        "amount": "10000000"
                    }
                ],
                "max_deposit_period": "600s",
                "voting_period": "600s",
                "quorum": "0.200000000000000000",
                "threshold": "0.500000000000000000",
                "veto_threshold": "0.200000000000000000",
                "min_initial_deposit_ratio": "0.000000000000000000",
                "proposal_cancel_ratio": "0.500000000000000000",
                "proposal_cancel_dest": "",
                "expedited_voting_period": "300s",
                "expedited_threshold": "0.667000000000000000",
                "expedited_min_deposit": [
                    {
                        "denom": "oceanx",
                        "amount": "50000000"
                    }
                ],
                "burn_vote_quorum": false,
                "burn_proposal_deposit_prevote": false,
                "burn_vote_veto": true,
                "min_deposit_ratio": "0.010000000000000000"
            }
        }
    ],
    "metadata": "ipfs://QmQsSVnCrjpvoSauKLVvgoWvBLQEcwPHMTmbhsnk2i5WeV",
    "deposit": "10000000oceanx",
    "title": "Reduce Governance Periods to 10 Minutes",
    "summary": "This proposal reduces the voting period and max deposit period from 7 hours to 10 minutes for faster governance cycles.",
    "expedited": false
}
EOF
```

Then submit the proposal with

```shell
./unioceand tx gov submit-proposal proposal.json \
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

./unioceand tx gov vote 2 yes \
 --from val-key1 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode2 bash

./unioceand tx gov vote 2 yes \
 --from val-key2 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode3 bash

./unioceand tx gov vote 2 yes \
 --from val-key3 \
 --chain-id uniocean_684-1 \
 --keyring-backend file \
 --gas=auto \
 --gas-adjustment=1.5 \
 --gas-prices=200000000000oceanx \
 -y

sudo docker exec -it unioceannode4 bash

./unioceand tx gov vote 2 yes \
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
./unioceand query gov tally 2
```