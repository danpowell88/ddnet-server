# ddnet-server

Docker image for a [DDNet](https://ddnet.org) (DDraceNetwork) server: Debian's `ddnet-server` package (19.x) plus the official DDNet **Novice** map pack from [ddnet/ddnet-maps](https://github.com/ddnet/ddnet-maps), with a vote entry for every map.

- Runs as an unprivileged user and needs no capabilities; works with a read-only root filesystem.
- `/ddnet` holds `server.cfg` (created once with the map votes; edit freely), the sqlite ranks database and logs.
- DDNet, Teeworlds 0.6 and 0.7 clients can join. The server registers with the DDNet master (`REGISTER=1`).
- GitHub Actions builds `ghcr.io/danpowell88/ddnet-server:latest` on every push and weekly.

```sh
docker run -d --name ddnet -p 8303:8303/udp -v /path/to/ddnet-data:/ddnet \
  --read-only --tmpfs /tmp --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e NAME="My DDNet server" ghcr.io/danpowell88/ddnet-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `8303` | UDP port |
| `NAME` | `DDNet` | Server name |
| `MAP` | `Tutorial` | Starting map |
| `MAXCLIENTS` | `32` | Player slots |
| `REGISTER` | `1` | Register with the DDNet master |
| `EXTRA_ARGS` | | Extra console commands (`;`-separated) |

The rcon password is random on each start unless you set `sv_rcon_password` in `server.cfg`.
