#!/bin/bash
# snap_heavy.sh: cpu140's snaps.sh for one more Daytona 2 snapshot, at frame 7288 of the same scripted race (the
# stretch 7285-7297 is the heaviest sustained one in sm/d2r_cpu_frames.csv: 793-797 k instructions a loop against
# 4302's 749 k). cpu78's Supermodel binary read in place; my own copy of the run folder; everything written here.
X=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; SMB=$X/../cpu78/sm/src/bin/supermodel
cd $X/sm/run; G=daytona2
if [ -f NVRAM/$G.nv.orig ]; then cp NVRAM/$G.nv.orig NVRAM/$G.nv; else rm -f NVRAM/$G.nv; fi
env -u WAYLAND_DISPLAY SDL_VIDEODRIVER=x11 M3CPU=$X/sm/d2h M3DUMP_EXIT=7300 \
  M3SNAP=$X/snap_rep/d2h M3SNAP_PC=4C764 M3SNAP_AT=7288 M3LOOPPC=4C6FC M3IOLOG=$X/snap_rep/d2h_io.txt M3IO_SNAPWIN=8 \
  M3IDLE=4C6CC-4C6D4,4C73C-4C744,4C754-4C760 M3CPI=1 M3CPI_FPU=1 M3CPI_FPU_ONLY=ref66 M3PCWIN=7250-7300 M3DIS=1 \
  M3PLAY=drive M3PLAY_STEER=0:6C M3PLAY_STARTN=400 \
  systemd-run --user --scope -q -p MemoryMax=7G nice xvfb-run -n 131 -s "-screen 0 160x120x24 +extension GLX" \
  $SMB /home/ben/roms/Model3/$G.zip -no-throttle -no-vsync -no-sound -no-dsb -no-gpu-thread -no-idle-skip > $X/sm/d2h.out 2>&1
echo "exit $?" >> $X/sm/d2h.out
