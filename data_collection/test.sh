#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --nodes=2
#flux: --nslots=4
#flux: --gpus-per-slot=1
#flux: --cores-per-slot=1
#flux: --time-limit=5m
#flux: --exclusive


flux run -N 2 -n 4 -g 1 -c 1 ../build/acg-hip --comm mpi --solver acg-device ../494_bus/494_bus.mtx --halo-stats halo_stats.json