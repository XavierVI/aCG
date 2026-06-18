#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --nodes=1
#flux: --nslots=4
#flux: --time-limit=5m
#flux: --exclusive


module load rocm/6.4.3 cray-mpich/9.0.1 craype-accel-amd-gfx942

export MPICH_GPU_SUPPORT_ENABLED=1

NNODES=$(flux resource list -no {nnodes})
PROCS=$((NNODES * 4))

echo "Performing aCG parameter sweep"
echo "  Nodes: $NNODES"
echo "  Slots: $PROCS"

python3 generate_cmds.py --num-nodes $NNODES --num-procs $PROCS --min-iterations 100 --max-iterations 200

bash acg_commands.sh