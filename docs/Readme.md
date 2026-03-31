# Steps and tips for setting up a development environment for this project

So actually things are not that simple in here, because we have a lot of dependencies and some of them are not that easy to set up. But here are some steps and tips which i followed:

1. I downloaded the config from each validator node.
2. Then i change its peer id to docker container names, so that they can communicate with each other.

3. Now we will create a tar of all the required files and push it to the testing server, so that we can use it in our docker containers.

    ```bash
    tar -czvf uniocean-testing-docker-v1.tar.gz  uniocean-node1/ uniocean-node2/ uniocean-node3/ uniocean-node4/ docker-compose.yaml build/ price-feeder/
    ```

4. Now we will send this tar file to the testing server using scp, you can use any method you prefer, but scp is simple and easy to use.

    ```bash
    scp uniocean-testing-docker-v1.tar.gz ubuntu@54.38.45.175:/home/ubuntu/zeeve/uniocean-testnet/
    ```

5. Once we have the tar file on the testing server, we will extract it and then we will have all the files we need to run our docker containers.

    ```bash
    tar -xzvf uniocean-testing-docker-v1.tar.gz -C /home/ubuntu/zeeve/uniocean-testnet/
    ```

6. Now we will use rsync to copy the data to the testing server, this way we can keep the permissions and also we can exclude some files which are not needed in the docker containers.

    ```bash
    # Set your paths for clarity
    SOURCE_DATA="/home/ubuntu/zeeve/backup-work/uniocean_snapshot/data/"
    TARGET_BASE="/home/ubuntu/zeeve/uniocean-testnet"

    # Loop through nodes 1 to 4
    for i in {1..4}; do
        echo "Syncing snapshot to uniocean-node$i..."
        # -a: archive mode (preserves permissions/symlinks)
        # --info=progress2: gives a clean, overall progress bar instead of printing every file
        # --exclude: prevents overwriting the node's specific validator state
        rsync -a --info=progress2 --exclude='priv_validator_state.json' "$SOURCE_DATA" "$TARGET_BASE/uniocean-node$i/data/"
    done

    echo "All nodes synced successfully."
    ```

    this will take some time depending on the size of the snapshot, but once it's done we will have all the data we need to run our docker containers.

7. Now before we run the docker containers, we will see if there is already running containers and if there are we will stop them and remove them, this way we can avoid any conflicts.

    ```bash
    # Check for running containers and stop/remove them
    sudo docker ps -al

    sudo docker images

    sudo docker rmi uniocean:v1 uniocean-testnet-price-feeder:latest
    ```

8. Now we will build our docker images, this will take some time depending on your internet speed and the resources of your machine.

```bash
sudo docker build -t uniocean:v1 ./build/

sudo docker compose up -d --build

sudo docker ps

sudo docker logs -f price-feeder --tail 100

sudo docker logs -f unioceannode1 --tail 100

# adding the authorized relayer
sudo docker exec -it unioceannode1 bash

# after adding the authorized relayer
sudo docker compose restart price-feeder
```
