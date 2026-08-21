#!/bin/bash

export FI_CXI_RDZV_THRESHOLD=$1
export FI_CXI_RX_MATCH_MODE=$2
export MPICH_GPU_IPC_ENABLED=$3
export MPICH_ASYNC_PROGRESS=$4

MAX_ITERATIONS=$5
MATRIX=$6

# Additional MPI/libfabric tuning parameters, in the same order the active
# learning pool writes them to params.csv and generate_cmds.py passes them.
# These are NOT encoded in the log file name (it is already close to the 255
# character limit); the solver getenv()s them and prints them into the log,
# where data.py parses them into database columns.
#
# A caller that passes only the first six arguments (e.g. test.sh) leaves these
# exported as empty strings rather than unset, so the solver prints an empty
# value instead of "unset" for them; that is accepted rather than guarded here.
export MPICH_GPU_IPC_THRESHOLD=$7
export MPICH_ALLREDUCE_MAX_SMP_SIZE=$8
export MPICH_ALLREDUCE_GPU_MAX_SMP_SIZE=$9
export MPICH_ALLREDUCE_BLK_SIZE=${10}
export MPICH_OFI_CQ_STALL=${11}
export MPICH_ALLREDUCE_NO_SMP=${12}
export MPICH_SMP_SINGLE_COPY_SIZE=${13}
export MPICH_SMP_SINGLE_COPY_MODE=${14}
export MPICH_SHM_PROGRESS_MAX_BATCH_SIZE=${15}
export FI_CXI_RDZV_EAGER_SIZE=${16}
export FI_CXI_REQ_BUF_MAX_CACHED=${17}
export FI_CXI_REQ_BUF_MIN_POSTED=${18}
export FI_CXI_OFLOW_BUF_SIZE=${19}
export FI_CXI_OFLOW_BUF_COUNT=${20}
export FI_CXI_DEFAULT_CQ_SIZE=${21}
export FI_CXI_DEFAULT_TX_SIZE=${22}

# export ROCR_VISIBLE_DEVICES=$FLUX_TASK_LOCAL_ID
MATRIX_NAME=$(basename $MATRIX)

#BASE=halo_stats_NODES-${FLUX_JOB_NNODES}_PROCS-${FLUX_JOB_SIZE}_RDZV-${FI_CXI_RDZV_THRESHOLD}_MATCH-${FI_CXI_RX_MATCH_MODE}_IPC-${MPICH_GPU_IPC_ENABLED}_ASYNC-${MPICH_ASYNC_PROGRESS}_ITERATIONS-${MAX_ITERATIONS}_MAT-${MATRIX_NAME}

BASE=halo_stats_${FLUX_JOB_ID}_NODES-${FLUX_JOB_NNODES}_PROCS-${FLUX_JOB_SIZE}_RDZV-${FI_CXI_RDZV_THRESHOLD}_MATCH-${FI_CXI_RX_MATCH_MODE}_IPC-${MPICH_GPU_IPC_ENABLED}_ASYNC-${MPICH_ASYNC_PROGRESS}_ITERATIONS-${MAX_ITERATIONS}_MAT-${MATRIX_NAME}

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

/g/g17/barr27/lustre5/AI-Performance-Modeling/scripts/aCG_experiments/aCG/build/acg-hip --binary --comm mpi --solver acg --halo-stats $JSON_FILE --max-iterations $MAX_ITERATIONS --residual-rtol 0 -q $MATRIX 2>&1 | tee $LOG_FILE

# /g/g17/barr27/workspace/aCG/build/acg-hip --comm mpi --solver acg --halo-stats $JSON_FILE --max-iterations $MAX_ITERATIONS --residual-rtol 0 -q $MATRIX 2>&1 | tee $LOG_FILE

