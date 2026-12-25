S=@WORK@; cd ${PROJ:-/home/user/hearthmoor}
[ -f $S/q_times.txt ] && cp $S/q_times.txt $S/q_last.txt; rm -f $S/q_times.txt; [ -s $S/q_last.txt ] || echo '0 none none' > $S/q_last.txt
for s in givers skills make combat quests systems house hunter ui sound sailing crabs fixes bags text styles beat stroke weather exchange together company quick packs:hearth clicks reach rules crowd pad packs:{finale,vale,tallowgate,fen,north,kettle,glass,sands,jungle,seas,ocean,extras,peaks,mastery,stair,contracts,loose,trades,laurels,tales,frost,beasts,giants,night,hedge,viaduct,moths,embers,thing,runaway,corners,notice}; do echo "suite $s"; done > $S/q_jobs.txt
for d in 15,20,25,30,35 40,45,50,55 60,65,70,75 80,85,90 95,100; do echo "delve $d"; done >> $S/q_jobs.txt
for f in 1 2 3 4; do echo "fuzz $f"; done >> $S/q_jobs.txt
# the longest first, going by the last run
awk 'NR==FNR{t[$2" "$3]=$1;next}{print (($0 in t)?t[$0]:60), $0}' $S/q_last.txt $S/q_jobs.txt | sort -rn | cut -d' ' -f2- | xargs -P 4 -L 1 bash $S/one.sh
for b in "walk,fight items people save" "build hunt sail ui" "touch market"; do bash $S/ch.sh $b | grep -a "TOTAL\|FAIL" | cut -c1-200; done
bash $S/hands.sh walk items people fight save build hunt sail ui touch market talk | cut -c1-240   # the same with fingers
T=170 bash $S/padtest.sh pad padbag padwindows padfight 2>/dev/null; T=170 bash $S/padtest.sh padsea 2>/dev/null   # and with a controller
echo "jobs: $(wc -l < $S/q_times.txt) of $(wc -l < $S/q_jobs.txt)"; echo ALLDONE
