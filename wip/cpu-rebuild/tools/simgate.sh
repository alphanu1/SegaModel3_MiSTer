# sourced: runsim LOG CMD...: runs CMD (nice, 7 GB cap, timeout TMO, default 3h) once fewer than MAXS (2) of my sims
# run (processes whose cwd is under dfront), the check and the start under logs/sim.lock; returns when CMD ends
GA=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild
mine() { ps -eo pid,comm | awk '$2 ~ /^V(fpu_tb_top|ppc_core|ppc_cpu|ppc_dcache|ppc_icache|cpurep_tb)$/ {print $1}' |
         while read p; do case "$(readlink /proc/$p/cwd 2>/dev/null)" in $GA*) echo x;; esac; done | wc -l; }
runsim() { local L=$1; shift; local P
  { flock 8; while [ "$(mine)" -ge ${MAXS:-2} ]; do sleep 10; done
    timeout ${TMO:-3h} systemd-run --user --scope -q -p MemoryMax=7G nice "$@" > $L 2>&1 8>&- & P=$!
    sleep 5; flock -u 8; wait $P; } 8>$GA/logs/sim.lock; }
