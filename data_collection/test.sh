#!/bin/bash
#flux: --job-name=aCG
#flux: --output=flux_logs/{{name}}_{{jobid}}.out
#flux: #--error=flux_logs/{{name}}_{{jobid}}.err
#flux: --queue=pdebug
#flux: --nodes=1
#flux: --nslots=4
#flux: --time-limit=5m

export MPICH_GPU_SUPPORT_ENABLED=1
MATRIX=../matrices/matrix_bins/Flan_1565.bin

NNODES=$(flux resource list -no {nnodes})
PROCS=$((NNODES * 4))

MIN_ITERATIONS=100
MAX_ITERATIONS=300


# set up the output directory
export SUBMISSION_DIR=$(pwd)
export LUSTRE_OUTPUT_DIR=/p/lustre5/$(whoami)/acg_study

mkdir -p "$LUSTRE_OUTPUT_DIR"
mkdir -p "$LUSTRE_OUTPUT_DIR/../matrices/matrix_bins"
cp $SUBMISSION_DIR/../matrices/matrix_bins/* $LUSTRE_OUTPUT_DIR/../matrices/matrix_bins/
cp $SUBMISSION_DIR/aCG_wrapper.sh $LUSTRE_OUTPUT_DIR/
cp $SUBMISSION_DIR/*.py $LUSTRE_OUTPUT_DIR/
cd $LUSTRE_OUTPUT_DIR

echo "Entered directory: $(pwd)"
echo "Submission directory: $SUBMISSION_DIR"
echo "Running aCG with"
echo "  Nodes: $NNODES"
echo "  Slots: $PROCS"

python3 generate_cmds.py --num-nodes $NNODES --num-procs $PROCS --min-iterations $MIN_ITERATIONS --max-iterations $MAX_ITERATIONS
cp acg_commands.sh $SUBMISSION_DIR/

module load rocm/6.4.3 cray-mpich/9.0.1 craype-accel-amd-gfx942
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 software 0 0 100 ../matrices/matrix_bins/Flan_1565.bin

# equivalent to flux wait --all, but this adds the output of the submitted jobs
# to the batch's output file
flux watch --all
