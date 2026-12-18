# DDNet (DDraceNetwork) dedicated server: Debian's ddnet-server package plus the official DDNet "Novice" map pack.
FROM debian:trixie-slim AS maps
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/*
# Official DDNet map repository (the maps the ddnet.org servers run); only the Novice tier is included.
RUN git clone --depth 1 --filter=blob:none --sparse https://github.com/ddnet/ddnet-maps /src && \
    cd /src && git sparse-checkout set types/novice && \
    mkdir -p /out/maps && cp types/novice/maps/*.map /out/maps/ && cp types/novice/maps.txt /out/novice-maps.txt 2>/dev/null || true; \
    ls /out/maps | wc -l

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="DDNet dedicated server" \
      org.opencontainers.image.source="https://github.com/danpowell88/ddnet-server"
RUN apt-get update && apt-get install -y --no-install-recommends ddnet-server ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /ddnet -s /usr/sbin/nologin ddnet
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
