#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --requires=host:tuolumne1033
#flux: #--requires=host:tuolumne[1033-1034]
#flux: #--requires=host:tuolumne[1033-1036]
#flux: --nodes=1
#flux: --nslots=4
#flux: --time-limit=1h
#flux: --exclusive

# the number of replications per feature
REPLICATIONS=5
MIN_ITERATIONS=100
MAX_ITERATIONS=100

# SETUP
module load rocm/6.4.3 cray-mpich/9.0.1 craype-accel-amd-gfx942
source ../.venv/bin/activate

export MPICH_GPU_SUPPORT_ENABLED=1

NNODES=$(flux resource list -no {nnodes})
PROCS=$((NNODES * 4))

# set up the output directory
export SUBMISSION_DIR=$(pwd)
export LUSTRE_OUTPUT_DIR=/p/lustre5/$(whoami)/acg_study
mkdir -p "$LUSTRE_OUTPUT_DIR"

cp -r "$SUBMISSION_DIR/../matrices/" "$LUSTRE_OUTPUT_DIR/.."
cp "$SUBMISSION_DIR/aCG_wrapper.sh" "$LUSTRE_OUTPUT_DIR/"
cp "$SUBMISSION_DIR/generate_cmds.py" "$LUSTRE_OUTPUT_DIR/"
cp "$SUBMISSION_DIR/data.py" "$LUSTRE_OUTPUT_DIR/"

cd "$LUSTRE_OUTPUT_DIR"

echo "Entered directory: $(pwd)"
echo "Submission directory: $SUBMISSION_DIR"
echo "Performing aCG parameter sweep"
echo "  Nodes: $NNODES"
echo "  Slots: $PROCS"

python3 generate_cmds.py --num-nodes $NNODES --num-procs $PROCS --min-iterations $MIN_ITERATIONS --max-iterations $MAX_ITERATIONS

# copy the generated commands to the submission directory
# for later reference
cp acg_commands.sh $SUBMISSION_DIR/

for i in $(seq 1 $REPLICATIONS); do

  echo "Replication $i/$REPLICATIONS"
  bash acg_commands.sh
    
  # wait for all jobs to complete
  flux job wait --all

  python data.py --logs=./ --db=$HOME/data/acg_results.duckdb --table=acg_runs --append
  # clean up the output directory
  rm halo_stats_*.log halo_stats_*.json

done
