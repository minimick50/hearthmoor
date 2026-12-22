#!/bin/bash
# slot.sh <command...> : waits for one of 4 places, so that the machine is never overloaded, then runs the command
S=/tmp/claude-0/s/547750575692/scratchpad
while true; do for i in 1 2 3 4; do exec 8>$S/slots/$i; if flock -n 8; then "$@"; exit $?; fi; done; sleep 0.7; done
