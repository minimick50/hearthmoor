#!/bin/bash
# pairs.sh N : the two-player check N times over, one line each in pairs.out
S=@WORK@; cd $S; : > pairs.out
for k in $(seq $1); do rm -f same_a same_b; bash rooms.sh start > /dev/null 2>&1; sleep 3; timeout 200 bash pair2.sh > pair2.log 2>&1; echo "$k $(python3 same.py 2>&1 | tail -1 | cut -c1-400)" >> pairs.out; bash rooms.sh stop > /dev/null 2>&1; cd $S; done; echo DONE >> pairs.out
