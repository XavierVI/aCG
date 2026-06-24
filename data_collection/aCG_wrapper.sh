#!/bin/bash

export FI_CXI_RDZV_THRESHOLD=$1
export FI_CXI_RX_MATCH_MODE=$2
export MPICH_GPU_IPC_ENABLED=$3
export MPICH_ASYNC_PROGRESS=$4

MAX_ITERATIONS=$5
MATRIX=$6

# export ROCR_VISIBLE_DEVICES=$FLUX_TASK_LOCAL_ID
MATRIX_NAME=$(basename $MATRIX)

BASE=halo_stats_NODES-${FLUX_JOB_NNODES}_PROCS-${FLUX_JOB_SIZE}_RDZV-${FI_CXI_RDZV_THRESHOLD}_MATCH-${FI_CXI_RX_MATCH_MODE}_IPC-${MPICH_GPU_IPC_ENABLED}_ASYNC-${MPICH_ASYNC_PROGRESS}_ITERATIONS-${MAX_ITERATIONS}_MAT-${MATRIX_NAME}
JSON_FILE=${BASE}.json
LOG_FILE=${BASE}.log

# if [ $FLUX_TASK_LOCAL_ID -eq 0 ]; then
#     echo "Running aCG with the following parameters:"
#     echo "FI_CXI_RDZV_THRESHOLD: $FI_CXI_RDZV_THRESHOLD"
#     echo "FI_CXI_RX_MATCH_MODE: $FI_CXI_RX_MATCH_MODE"
#     echo "MPICH_GPU_IPC_ENABLED: $MPICH_GPU_IPC_ENABLED"
#     echo "MPICH_ASYNC_PROGRESS: $MPICH_ASYNC_PROGRESS"
#     echo "MAX_ITERATIONS: $MAX_ITERATIONS"
#     echo "MATRIX: $MATRIX"
#     echo "JSON_FILE: $JSON_FILE"
#     echo "LOG_FILE: $LOG_FILE"
#     echo "SUBMISSION_DIR: $SUBMISSION_DIR"
# fi

# /g/g17/barr27/workspace/aCG/build/acg-hip --binary --comm mpi --solver acg --halo-stats $JSON_FILE --max-iterations $MAX_ITERATIONS --residual-rtol 0 -q $MATRIX 2>&1 | tee $LOG_FILE

/g/g17/barr27/workspace/aCG/build/acg-hip --comm mpi --solver acg --halo-stats $JSON_FILE --max-iterations $MAX_ITERATIONS --residual-rtol 0 -q $MATRIX 2>&1 | tee $LOG_FILE

