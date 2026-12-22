S=/tmp/claude-0/s/547750575692/scratchpad
LP_NUM_THREADS=2 /home/user/hearthmoor/builds/linux/Hearthmoor.x86_64 --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 > $S/lin_run.log 2>&1 & P=$!
sleep 8; ffmpeg -y -loglevel error -f x11grab -video_size 1280x720 -i $DISPLAY -frames:v 1 $S/lin1.png
xdotool mousemove 640 500; sleep 0.5; xdotool click 1; sleep 4
ffmpeg -y -loglevel error -f x11grab -video_size 1280x720 -i $DISPLAY -frames:v 1 $S/lin2.png
sleep 32; kill $P; wait $P 2>/dev/null
