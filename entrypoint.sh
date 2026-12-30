#!/bin/sh
# Prepare /ddnet (storage paths, default server.cfg with map votes) and run DDNet-Server.
set -eu
cd /ddnet
# Search order: user dir (/ddnet), the bundled Novice pack, then the official data dir.
cat > storage.cfg <<CFG
add_path \$USERDIR
add_path /opt/ddnet-extra
add_path /opt/ddnet/data
add_path \$CURRENTDIR
CFG
if [ ! -e server.cfg ]; then
  {
    echo "# DDNet server settings (created once; edit freely). See https://ddnet.org/settingscommands/"
    echo "sv_vote_kick 1"
    echo "sv_vote_spectate 1"
    echo "sv_vote_time 25"
    echo "sv_vote_majority 1"
    echo "sv_spamprotection 1"
    echo "sv_rescue 1"
    echo "sv_show_others_default 1"
    echo "sv_motd \"Welcome! Vote a map from the call-vote menu.\""
    # (the package's own autoexec already adds votes for its starter maps: Tutorial, LearnToPlay, Gold Mine, ...)
    echo "add_vote \"--- Novice ---\" \"info\""
    for f in /opt/ddnet-extra/maps/*.map; do m=$(basename "$f" .map); echo "add_vote \"$m\" \"change_map \\\"$m\\\"\""; done
  } > server.cfg
fi
exec /opt/ddnet/DDNet-Server "sv_port $PORT; sv_name \"$NAME\"; sv_map \"$MAP\"; sv_max_clients $MAXCLIENTS; sv_register $REGISTER; exec server.cfg; $EXTRA_ARGS"
