#!/bin/bash
# one.sh kind name : one test job, for the queue. Prints its result lines in one go.
S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}; s=$(date +%s); n=${2//[,:]/_}; L=$S/q_$1_$n.log
case $1 in
 suite) XDG_DATA_HOME=$S/home_q_$n timeout 300 godot --headless --path . -- --test $2 > $L 2>&1; e=$?
   o="== $2: $(grep -a TOTAL $L) exit $e"$'\n'"$(grep -aE 'FAIL|SCRIPT ERROR|^ERROR' -A1 $L | grep -v '^--' | cut -c1-230 | awk '!a[$0]++' | head -6)";;
 delve) DELVE=$2 XDG_DATA_HOME=$S/home_q_d$n timeout 300 godot --headless --path . -- --test packs:delves > $L 2>&1
   o="$(grep -a 'ERROR' -A2 $L | awk '!a[$0]++' | head -8 | cut -c1-200; grep -a 'won \|FAIL' $L | cut -c1-200)";;
 fuzz) LOUD=1 FUZZ=$2,5 XDG_DATA_HOME=$S/home_z$2 timeout 240 godot --headless --path . -- --test fuzz > $L 2>&1; e=$?
   o="== fuzz $2: $(grep -a TOTAL $L) exit $e"$'\n'"$(grep -aE 'FAIL|ERROR' -A2 $L | cut -c1-230 | awk '!a[$0]++' | head -8)";;
esac
echo "$(($(date +%s)-s)) $1 $2" >> $S/q_times.txt; printf '%s\n' "$o" | grep -v '^$'
