#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --nodes=1
#flux: --nslots=4
#flux: --time-limit=5m

export MPICH_GPU_SUPPORT_ENABLED=1
MATRIX=../matrices/Stranke94/Stranke94.mtx

NNODES=$(flux resource list -no {nnodes})
PROCS=$((NNODES * 4))

echo "Running aCG on matrix: $MATRIX"
echo "  Nodes: $NNODES"
echo "  Slots: $PROCS"

module load rocm/6.4.3 cray-mpich/9.0.1 craype-accel-amd-gfx942
flux run -N 1 -n 4 ../build/acg-hip --comm mpi --solver acg --halo-stats halo_stats.json --residual-rtol 0 -q $MATRIX