#!/bin/bash
# Continue the wetting run (part 3). Run from inside the folder that holds SystemWet3.conf, System/ and SystemWet2/ :
#   NAMD=/path/to/namd3 nohup bash job_continue3.sh > job3.out 2>&1 &
cd "$(dirname "$0")" || exit 1
export CUDA_VISIBLE_DEVICES=0
NAMD="${NAMD:?set NAMD=/path/to/namd3 before running}"

for f in System/system.psf System/system.pdb System/fix.pdb SystemWet3.conf \
         SystemWet2/SystemWet2.restart.coor SystemWet2/SystemWet2.restart.vel SystemWet2/SystemWet2.restart.xsc \
         ../inputs/par_all36m_prot.prm ../inputs/par_all36_na.prm ../inputs/par_all36_carb.prm \
         ../inputs/par_all36_lipid.prm ../inputs/par_all36_cgenff.prm ../inputs/NMP.prm; do
    [ -s "$f" ] || { echo "MISSING FILE: $f"; exit 1; }
done
[ -x "$NAMD" ] || { echo "NAMD not found: $NAMD"; exit 1; }

echo "start: $(date)"
mkdir -p SystemWet3
"$NAMD" +p8 SystemWet3.conf > SystemWet3/SystemWet3.log 2> SystemWet3/SystemWet3.err
if grep -q WallClock SystemWet3/SystemWet3.log; then
    echo "SystemWet3 finished: $(date)"
else
    echo "SystemWet3 FAILED. Last lines:"; tail -n 25 SystemWet3/SystemWet3.log; tail -n 25 SystemWet3/SystemWet3.err
fi
