export WINEPREFIX=@WORK@/win/p2 WINEDEBUG=-all LP_NUM_THREADS=3 HOME=@WORK@/win/home
cd @WORK@/win; /usr/lib/wine/wine64 ./${EXE:-Hearthmoor.exe} --rendering-driver ${DRV:-opengl3} --audio-driver Dummy --resolution 1280x720 > run.log 2>&1 &
sleep ${W1:-40}; ffmpeg -y -loglevel error -f x11grab -video_size 1280x720 -i $DISPLAY -frames:v 1 w1.png
xdotool mousemove 270 498; sleep 0.5; xdotool click 1; sleep ${W2:-15}; ffmpeg -y -loglevel error -f x11grab -video_size 1280x720 -i $DISPLAY -frames:v 1 w2.png
/usr/lib/wine/wineserver -k; sleep 1
