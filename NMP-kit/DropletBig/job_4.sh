#!/bin/bash
# Continue the wetting run (part 4). Run from inside the folder that holds SystemWet3.conf, System/ and SystemWet2/ :
#   NAMD=/path/to/namd3 nohup bash job_continue4.sh > job4.out 2>&1 &
cd "$(dirname "$0")" || exit 1
export CUDA_VISIBLE_DEVICES=0
NAMD="${NAMD:?set NAMD=/path/to/namd3 before running}"

for f in System/system.psf System/system.pdb System/fix.pdb SystemWet4.conf \
         SystemWet3/SystemWet3.restart.coor SystemWet3/SystemWet3.restart.vel SystemWet3/SystemWet3.restart.xsc \
         ../inputs/par_all36m_prot.prm ../inputs/par_all36_na.prm ../inputs/par_all36_carb.prm \
         ../inputs/par_all36_lipid.prm ../inputs/par_all36_cgenff.prm ../inputs/NMP.prm; do
    [ -s "$f" ] || { echo "MISSING FILE: $f"; exit 1; }
done
[ -x "$NAMD" ] || { echo "NAMD not found: $NAMD"; exit 1; }

echo "start: $(date)"
mkdir -p SystemWet4
"$NAMD" +p8 SystemWet4.conf > SystemWet4/SystemWet4.log 2> SystemWet4/SystemWet4.err
if grep -q WallClock SystemWet4/SystemWet4.log; then
    echo "SystemWet3 finished: $(date)"
else
    echo "SystemWet3 FAILED. Last lines:"; tail -n 25 SystemWet4/SystemWet4.log; tail -n 25 SystemWet4/SystemWet4.err
fi
