FROM debian:trixie-slim AS builder

RUN apt-get update -y \
 && apt-get upgrade -y \
 && apt-get install -y \
    build-essential \
    cmake \
    curl \
    unzip \
    git \
    libsdl2-dev \
    libsdl2-mixer-dev \
    libcurl4-openssl-dev \
    libpng-dev \
    libupnp-dev \
    libgme-dev \
    nasm \
 && apt-get clean

RUN adduser --disabled-password srb2kart
USER srb2kart

ARG KART_TAG="v1.6"
ARG ASSETS_URL="https://github.com/STJr/Kart-Public/releases/download/${KART_TAG}/AssetsLinuxOnly.zip"

WORKDIR /home/srb2kart
RUN git clone https://github.com/STJr/Kart-Public.git
WORKDIR /home/srb2kart/Kart-Public
RUN git checkout ${KART_TAG} \
 && mkdir -p assets/installer \
 && curl -fSL ${ASSETS_URL} -o assets.zip \
 && unzip assets.zip -d assets/installer \
 && mkdir build \
 && cmake -S . -B build \
 && cd build \
 && make

# run server
FROM debian:trixie-slim AS main

RUN apt-get update -y \
 && apt-get upgrade -y \
 && apt-get install -y \
    unzip \
    libcurl4 \
    libgme0 \
    libpng16-16 \
    libsdl2-2.0-0 \
    libsdl2-mixer-2.0-0 \
 && apt-get clean

ARG KART_MAP="MAP01"
ARG KART_ADMIN_PASS=""

ENV KART_MAP=${KART_MAP}
ENV KART_ADMIN_PASS=${KART_ADMIN_PASS}

RUN adduser --disabled-password srb2kart
USER srb2kart

WORKDIR /home/srb2kart
COPY --chown=srb2kart --from=builder /home/srb2kart/Kart-Public/build/bin/srb2kart srb2kart
COPY --chown=srb2kart --from=builder /home/srb2kart/Kart-Public/assets.zip /tmp
RUN unzip /tmp/assets.zip -d . \
 && rm /tmp/assets.zip

COPY --chown=srb2kart addons/* .srb2kart/addons/
RUN rm .srb2kart/addons/.gitignore
COPY --chown=srb2kart kartserv.cfg .srb2kart/
COPY --chown=srb2kart entrypoint.sh ./

RUN chmod +x ./entrypoint.sh
ENTRYPOINT ./entrypoint.sh
