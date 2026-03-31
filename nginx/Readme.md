# Nginx Endpoint

| Endpoint Type                                     | Description                                                  |
| ------------------------------------------------- | ------------------------------------------------------------ |
| <https://dex-uniocean-test.zeeve.net/>            | Cosmos SDK RPC (mapped to `localhost:47657` -> node `26657`) |
| <https://dex-uniocean-test.zeeve.net/evm-rpc/>    | EVM RPC (`localhost:5545` -> node `8545`)                    |
| <https://dex-uniocean-test.zeeve.net/cosmos-rpc/> | Cosmos SDK RPC (`localhost:47657` -> node `26657`)           |
| <https://dex-uniocean-test.zeeve.net/cosmos-api/> | Cosmos REST API (`localhost:1317`)                           |
| <https://dex-uniocean-test.zeeve.net/grpc/>       | Cosmos gRPC (`localhost:9090`)                               |

## Nginx Config (HTTPS + Certbot)

```nginx
server {
 server_name dex-uniocean-test.zeeve.net;

 location / {
  proxy_pass http://localhost:47657/; # RPC port
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;
 }

 # EVM RPC
 location /evm-rpc/ {
  proxy_pass http://localhost:5545/;
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;
  add_header 'Access-Control-Allow-Origin' '*' always;
  add_header Access-Control-Allow-Methods GET,POST,OPTIONS;
  add_header Access-Control-Allow-Headers Content-Type;
 }

 location /grpc/ {
  grpc_pass grpc://localhost:9090;

  # CORS headers
  add_header 'Access-Control-Allow-Origin' '*' always;
  add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS' always;
  add_header 'Access-Control-Allow-Headers' 'Origin, Content-Type, Accept' always;

  # Handle preflight requests
  if ($request_method = OPTIONS) {
   add_header 'Access-Control-Allow-Origin' '*';
   add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS';
   add_header 'Access-Control-Allow-Headers' 'Origin, Content-Type, Accept';
   return 204;
  }
 }

 location /cosmos-rpc/ {
  proxy_pass http://localhost:47657/;
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;
  add_header Access-Control-Allow-Origin *;
  add_header Access-Control-Allow-Methods GET,POST,OPTIONS;
  add_header Access-Control-Allow-Headers Content-Type;
 }

 location /cosmos-api/ {
  proxy_pass http://localhost:1317/;
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;

  # CORS headers
  add_header 'Access-Control-Allow-Origin' '*' always;
  add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS' always;
  add_header 'Access-Control-Allow-Headers' 'Origin, Content-Type, Accept' always;

  # Handle preflight requests
  if ($request_method = OPTIONS) {
   add_header 'Access-Control-Allow-Origin' '*';
   add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS';
   add_header 'Access-Control-Allow-Headers' 'Origin, Content-Type, Accept';
   return 204;
  }
 }

 listen 443 ssl; # managed by Certbot
 ssl_certificate /etc/letsencrypt/live/dex-uniocean-test.zeeve.net/fullchain.pem; # managed by Certbot
 ssl_certificate_key /etc/letsencrypt/live/dex-uniocean-test.zeeve.net/privkey.pem; # managed by Certbot
 include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
 ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot
}
```
