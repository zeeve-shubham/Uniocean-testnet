FROM ubuntu:24.04

WORKDIR /opt/price-feeder

RUN apt-get update && apt-get install -y \
    bash \
    ca-certificates \
    curl \
    jq \
    vim \
    && rm -rf /var/lib/apt/lists/*

COPY build/unioceand /usr/local/bin/unioceand
COPY price-feeder/price-feeder /usr/local/bin/price-feeder
COPY price-feeder/config.yaml /opt/price-feeder/config.yaml

RUN chmod +x /usr/local/bin/unioceand /usr/local/bin/price-feeder