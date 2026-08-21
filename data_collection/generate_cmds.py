import argparse
import math
import subprocess
import itertools
from pathlib import Path
# from scipy.stats import qmc

import polars as pl

# matrices_paths = Path("../matrices/matrix_bins")
matrices_paths = Path("../matrices")
matrices = [
    # matrices_paths / "494_bus.mtx",
    # matrices_paths / "mesh_deform.mtx",
    # matrices_paths / "coPapersDBLP.mtx",
    matrices_paths / "Flan_1565/Flan_1565.mtx"
    # matrices_paths / "Flan_1565.bin"
    # matrices_paths / "Stranke94/Stranke94.mtx"
]


def get_mpi_env_params():
    # default is 2048
    # https://support.hpe.com/hpesc/public/docDisplay?docId=dp00005991en_us&page=user/libfabric_runtime_configurable_parameters.html&docLocale=en_US#fi_cxi_rdzv_threshold-5
    # but this source also says the default is 16,384
    # https://cpe.ext.hpe.com/docs/24.03/mpt/mpich/intro_mpi.html#libfabric-environment-variables-for-hpe-slingshot-nic-slingshot-11
    cxi_thresholds = [0, 65_536]
    # cxi_thresholds = [0, 65_536]
    cxi_rx_match_modes = ["software", "hybrid", "hardware"]
    mpich_gpu_ipc_enabled = [0, 1]
    mpich_async_progresses = [0, 1]

    return cxi_thresholds, cxi_rx_match_modes, mpich_gpu_ipc_enabled, mpich_async_progresses

def fetch_number_of_nodes(node_list):
    # Count the number of nodes in each part of the node list
    node_counts = {
        node: 0 for node in node_list.split(';')
    }
    for node in node_list.split(';'):
        if '-' in node:
            prefix = node.split('[')[0]
            range_part = node.split('[')[1].split(']')[0]
            start, end = map(int, range_part.split('-'))
            
            node_counts[node] += (end - start + 1)
        
        elif ',' in node:
            prefix = node.split('[')[0]
            list_part = node.split('[')[1].split(']')[0]
            nodes = list_part.split(',')
            
            for n in nodes:
                node_counts[node] += 1
        else:
            node_counts[node] += 1

    return node_counts

def generate_cmds(args):
    iterations = [i for i in range(args.min_iterations, args.max_iterations + 1, 100)]
    cxi_thresholds, cxi_rx_match_modes, mpich_gpu_ipc_enabled, mpich_async_progresses = get_mpi_env_params()

    # full factorial analysis
    params = itertools.product(
        cxi_thresholds,
        cxi_rx_match_modes,
        mpich_gpu_ipc_enabled,
        mpich_async_progresses,
        iterations,
        matrices
    )

    # LHS sampling
    # param_levels = [
    #     cxi_thresholds,
    #     cxi_rx_match_modes,
    #     mpich_gpu_ipc_enabled,
    #     mpich_async_progresses,
    #     iterations,
    #     matrices
    # ]

    # samples = qmc.LatinHypercube(d=len(param_levels)).random(n=args.N)
    # params = [tuple(p[int(s * len(p))] for s, p in zip(row, param_levels)) for row in samples]

    # NOTE: for now, we will just keep it at 4 tasks per node
    # to use as many GPUs as possible
    cmd_base = f"flux submit --flags=waitable -n {args.num_procs} -N {args.num_nodes} -x"
    script = "aCG_wrapper.sh"

    commands = []

    for p in params:
        cxi_threshold, cxi_rx_match_mode, mpich_gpu_ipc_enabled, mpich_async_progress, iterations, matrix = p
        tasks_per_node = max(args.num_procs // args.num_nodes, 1)

        cmd = (f"{cmd_base} {script} "
            f"{cxi_threshold} {cxi_rx_match_mode} {mpich_gpu_ipc_enabled} {mpich_async_progress} "
            f"{iterations} {matrix}"
        )

        commands.append(cmd)


    print(f"Generating {len(commands)} commands for aCG...")
    
    with open('acg_commands.sh', 'w') as f:
        f.write('#!/bin/bash\n')
        f.write('set -e\n')

        for i, cmd in enumerate(commands):
            f.write(cmd + '\n')

        # f.write("flux watch --all\n")
        # f.write("flux job wait --all\n")


def write_custom_commands_to_file(commands, filename):
    """
    Writes one flux submit command per line to filename, plus a checkpoint
    every 50 jobs that waits for the batch to finish, ingests the resulting
    logs into the DuckDB results database, and cleans up the run artifacts --
    so a long active-learning sweep does not accumulate thousands of
    unprocessed log/json files before they are collected.

    @param commands: list of complete "flux submit ..." command strings.
    @param filename: shell script path to write, e.g. "acg_commands.sh".
    """
    print(f"Generating {len(commands)} commands for aCG...")

    with open(filename, "w") as f:
        f.write("#!/bin/bash\n")
        f.write("set -e\n")

        for i, cmd in enumerate(commands):
            f.write(cmd + "\n")

            if (i + 1) % 50 == 0:
                # wait every 50 jobs
                f.write("\n")
                f.write("flux job wait --all\n")
                f.write("python data.py --logs=. --db=$HOME/data/acg_results.duckdb --table=acg_runs --append\n")
                # clean up the output directory
                f.write("rm halo_stats_*.log halo_stats_*.json\n")
                f.write("\n")


def generate_custom_cmds(args):
    """
    Reads a parameter file (as written by the active-learning loop's pool
    selection, "params.csv") and generates "acg_commands.sh": one
    "flux submit ... aCG_wrapper.sh ..." line per row.

    On Tuolumne, GPUs are not properly allocated to a job when the number of
    tasks (-n) is specified on flux submit; resources are given only as
    -N (nodes) and --tasks-per-node instead. aCG_wrapper.sh itself reads
    node/process counts back from FLUX_JOB_NNODES/FLUX_JOB_SIZE, so procs and
    nodes are not passed to it as arguments. No --output is set on the submit
    call either: aCG_wrapper.sh already tees its own output to a log file it
    names from the same FLUX_JOB_NNODES/FLUX_JOB_SIZE values, so redirecting
    flux's stdout there too would have two writers on the same path.

    @param args: parsed CLI args; args.param_file must be set.
    """
    if args.param_file is None:
        raise ValueError("Error: --param_file must be specified for custom command generation.")

    commands = []
    cmd_base = "flux submit --flags=waitable -x"
    run_script = "aCG_wrapper.sh"

    # column order matches what ActiveLearning._sample_pool_configs writes to
    # params.csv (src/ai_performance_modeling/training/active_learning.py). The
    # trailing 16 columns are the MPI/libfabric variables from the parameter
    # table in doc/acg-active-learning-experiments.md, listed in the exact order
    # aCG_wrapper.sh reads them as positional arguments $7 through $22.
    cols = [
        "procs", "nodes", "RDZV", "MATCH_MODE", "GPU_IPC", "ASYNC", "max_iters", "sparse_matrix",
        "MPICH_GPU_IPC_THRESHOLD",
        "MPICH_ALLREDUCE_MAX_SMP_SIZE",
        "MPICH_ALLREDUCE_GPU_MAX_SMP_SIZE",
        "MPICH_ALLREDUCE_BLK_SIZE",
        "MPICH_OFI_CQ_STALL",
        "MPICH_ALLREDUCE_NO_SMP",
        "MPICH_SMP_SINGLE_COPY_SIZE",
        "MPICH_SMP_SINGLE_COPY_MODE",
        "MPICH_SHM_PROGRESS_MAX_BATCH_SIZE",
        "FI_CXI_RDZV_EAGER_SIZE",
        "FI_CXI_REQ_BUF_MAX_CACHED",
        "FI_CXI_REQ_BUF_MIN_POSTED",
        "FI_CXI_OFLOW_BUF_SIZE",
        "FI_CXI_OFLOW_BUF_COUNT",
        "FI_CXI_DEFAULT_CQ_SIZE",
        "FI_CXI_DEFAULT_TX_SIZE",
    ]
    params = pl.read_csv(args.param_file)
    params = params.select(cols)

    for row in params.iter_rows():
        (procs, nodes, rdzv, match_mode, gpu_ipc, async_progress, max_iters, sparse_matrix,
         mpich_gpu_ipc_threshold,
         mpich_allreduce_max_smp_size,
         mpich_allreduce_gpu_max_smp_size,
         mpich_allreduce_blk_size,
         mpich_ofi_cq_stall,
         mpich_allreduce_no_smp,
         mpich_smp_single_copy_size,
         mpich_smp_single_copy_mode,
         mpich_shm_progress_max_batch_size,
         fi_cxi_rdzv_eager_size,
         fi_cxi_req_buf_max_cached,
         fi_cxi_req_buf_min_posted,
         fi_cxi_oflow_buf_size,
         fi_cxi_oflow_buf_count,
         fi_cxi_default_cq_size,
         fi_cxi_default_tx_size) = row

        tasks_per_node = max(procs // nodes, 1)
        matrix_path = matrices_paths / "matrix_bins" / f"{sparse_matrix}.bin"

        cmd = (
            f"{cmd_base} -N {nodes} --tasks-per-node={tasks_per_node} "
            f"{run_script} {rdzv} {match_mode} {gpu_ipc} {async_progress} {max_iters} {matrix_path} "
            f"{mpich_gpu_ipc_threshold} {mpich_allreduce_max_smp_size} "
            f"{mpich_allreduce_gpu_max_smp_size} {mpich_allreduce_blk_size} "
            f"{mpich_ofi_cq_stall} {mpich_allreduce_no_smp} "
            f"{mpich_smp_single_copy_size} {mpich_smp_single_copy_mode} "
            f"{mpich_shm_progress_max_batch_size} {fi_cxi_rdzv_eager_size} "
            f"{fi_cxi_req_buf_max_cached} {fi_cxi_req_buf_min_posted} "
            f"{fi_cxi_oflow_buf_size} {fi_cxi_oflow_buf_count} "
            f"{fi_cxi_default_cq_size} {fi_cxi_default_tx_size}"
        )

        commands.append(cmd)

    write_custom_commands_to_file(commands, "acg_commands.sh")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Generate flux commands for aCG.",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )

    parser.add_argument(
        "--num-nodes", type=int, default=1,
        help="Number of nodes to use for CG solver.",
    )
    parser.add_argument(
        "--num-procs", type=int, default=4,
        help="Number of processes to use for CG solver.",
    )
    parser.add_argument(
        "--min-iterations", type=int, default=100,
        help="Minimum number of iterations for CG solver.",
    )
    parser.add_argument(
        "--max-iterations", type=int, default=200,
        help="Maximum number of iterations for CG solver.",
    )
    parser.add_argument(
        "--param_file", type=str, default=None,
        help="Path to a file containing parameter combinations to run (optional).",
    )

    args = parser.parse_args()

    if args.param_file:
        generate_custom_cmds(args)
    else:
        generate_cmds(args)
