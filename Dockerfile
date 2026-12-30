# DDNet (DDraceNetwork) dedicated server: the official ddnet.org build (Debian's package lags several releases) plus the official DDNet "Novice" map pack.
FROM debian:trixie-slim AS maps
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
# Official DDNet map repository (the maps the ddnet.org servers run); only the Novice tier is included.
RUN git clone --depth 1 --filter=blob:none --sparse https://github.com/ddnet/ddnet-maps /src && \
    cd /src && git sparse-checkout set types/novice && \
    mkdir -p /out/maps && cp types/novice/maps/*.map /out/maps/ && cp types/novice/maps.txt /out/novice-maps.txt 2>/dev/null || true; \
    ls /out/maps | wc -l

FROM debian:trixie-slim AS game
ARG DDNET_VERSION=20.3
ARG DDNET_SHA256=b99e55ba3acd1f83aa7a175ef6ec022eeabae02b3c02b37fff85a533d590691d
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /d.tar.xz "https://ddnet.org/downloads/DDNet-${DDNET_VERSION}-linux_x86_64.tar.xz" && \
    echo "${DDNET_SHA256}  /d.tar.xz" | sha256sum -c - && \
    mkdir -p /src /out/data && tar -xJf /d.tar.xz -C /src --strip-components=1 && \
    cp /src/DDNet-Server /src/license.txt /out/ && cp -r /src/data/maps /src/data/*.cfg /out/data/ && ls -R /out | head -40

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="DDNet dedicated server" \
      org.opencontainers.image.source="https://github.com/danpowell88/ddnet-server"
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libcurl4t64 libsqlite3-0 libssl3t64 zlib1g libstdc++6 && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /ddnet -s /usr/sbin/nologin ddnet
COPY --from=game /out /opt/ddnet
RUN ldd /opt/ddnet/DDNet-Server && ! ldd /opt/ddnet/DDNet-Server | grep "not found"
COPY --from=maps /out /opt/ddnet-extra
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=8303 \
    NAME="DDNet" \
    MAP=Tutorial \
    MAXCLIENTS=32 \
    REGISTER=1 \
    EXTRA_ARGS="" \
    HOME=/ddnet
# /ddnet: working dir and user dir - server.cfg (votes, settings), sqlite ranks database, logs (persisted).
VOLUME ["/ddnet"]
USER ddnet
WORKDIR /ddnet
EXPOSE 8303/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
