#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --nodes=2
#flux: --nslots=4
#flux: --time-limit=20m
#flux: --exclusive

export MPICH_GPU_SUPPORT_ENABLED=1

module load rocm/6.4.3 cray-mpich/9.0.1 craype-accel-amd-gfx942
flux run -N 2 -n 4 ../build/acg-hip --comm mpi --solver acg --halo-stats halo_stats.json --residual-rtol 0 ../494_bus/494_bus.mtx