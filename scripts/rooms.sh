#!/bin/bash
# rooms.sh start|stop : the room service, on this machine, port 8799
S=@WORK@; cd /home/user/hearthmoor/service
if [ "$1" = stop ]; then [ -f $S/rooms.pid ] && kill -- -$(cat $S/rooms.pid) 2>/dev/null; rm -f $S/rooms.pid; exit; fi
export WRANGLER_SEND_METRICS=false CI=1; setsid npx wrangler dev --port 8799 --ip 127.0.0.1 ${ROOMVARS} --var "PAGES:https://minimick50.github.io http://localhost:8766 http://127.0.0.1:8766" > $S/rooms.log 2>&1 < /dev/null & echo $! > $S/rooms.pid
for i in $(seq 40); do curl -s --noproxy '*' http://127.0.0.1:8799/ 2>/dev/null | grep -q open && echo "rooms open" && exit; sleep 0.5; done; echo "did not start"; tail -5 $S/rooms.log
