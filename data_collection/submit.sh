#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --nodes=2
#flux: --nslots=8
#flux: #--requires=host:tuolumne[1033-1036]
#flux: --time-limit=5m
#flux: --exclusive


module load rocm/6.4.3 cray-mpich/9.0.1 craype-accel-amd-gfx942

export MPICH_GPU_SUPPORT_ENABLED=1

python3 generate_cmds.py --node-list "tuolumne[1035-1036]" --min-iterations 100 --max-iterations 100

bash acg_commands.sh