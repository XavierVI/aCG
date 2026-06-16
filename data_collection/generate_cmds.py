import argparse
import math
import subprocess
import itertools
from pathlib import Path


matrices_paths = Path("../matrices")
matrices = [
    # matrices_paths / "494_bus.mtx",
    # matrices_paths / "mesh_deform.mtx",
    # matrices_paths / "coPapersDBLP.mtx",
    # matrices_paths / "Flan_1565/Flan_1565.mtx"
    matrices_paths / "Stranke94/Stranke94.mtx"
]


def get_mpi_env_params():
    # default is 2048
    # https://support.hpe.com/hpesc/public/docDisplay?docId=dp00005991en_us&page=user/libfabric_runtime_configurable_parameters.html&docLocale=en_US#fi_cxi_rdzv_threshold-5
    # but this source also says the default is 16,384
    # https://cpe.ext.hpe.com/docs/24.03/mpt/mpich/intro_mpi.html#libfabric-environment-variables-for-hpe-slingshot-nic-slingshot-11
    cxi_thresholds = [0, 2048] # 8192, 16_384, 65_536]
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
    
    node_counts = fetch_number_of_nodes(args.node_list)

    params = itertools.product(
        cxi_thresholds,
        cxi_rx_match_modes,
        mpich_gpu_ipc_enabled,
        mpich_async_progresses,
        node_counts.keys(),
        iterations,
        matrices
    )

    # NOTE: for now, we will just keep it at 4 tasks per node
    # to use as many GPUs as possible
    cmd_base = "flux run -n 8"
    script = "aCG_wrapper.sh"

    commands = []

    for p in params:
        cxi_threshold, cxi_rx_match_mode, mpich_gpu_ipc_enabled, mpich_async_progress, nodes, iterations, matrix = p
        num_nodes = node_counts[nodes]
        tasks_per_node = max(2 // num_nodes, 1)

        cmd = (f"{cmd_base} -N {num_nodes} -x {script} "
            f"{cxi_threshold} {cxi_rx_match_mode} {mpich_gpu_ipc_enabled} {mpich_async_progress} "
            f"{iterations} {matrix} "
            f"{nodes}"
        )


        commands.append(cmd)


    print(f"Generating {len(commands)} commands for aCG...")
    
    with open('acg_commands.sh', 'w') as f:
        f.write('#!/bin/bash\n')
        f.write('set -e\n')

        for cmd in commands:
            f.write(cmd + '\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Generate flux commands for aCG.",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )

    parser.add_argument(
        "--node-list", type=str, default="",
        help="Comma-separated list of nodes to use for CG solver.",
    )
    parser.add_argument(
        "--min-iterations", type=int, default=100,
        help="Minimum number of iterations for CG solver.",
    )
    parser.add_argument(
        "--max-iterations", type=int, default=500,
        help="Maximum number of iterations for CG solver.",
    )

    args = parser.parse_args()
    
    if args.node_list == "":
        raise ValueError("No node list provided.")
        
    generate_cmds(args)
