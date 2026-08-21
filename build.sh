#!/bin/bash

# load modules
module load cmake
module load rocm/6.4.3
module load cray-mpich/9.0.1
# needed for GTL
module load craype-accel-amd-gfx942


# CRAY_MPICH_DIR is automatically set by 'module load cray-mpich'
MPI_INC_DIR="${CRAY_MPICH_DIR}/include"
# libunwind.so.1 needs to be explicitly added to the linker path
UNWIND_LINK_DIR="$ROCM_PATH/lib/llvm/lib"

export METIS_DIR=$HOME/workspace/spack/opt/spack/linux-zen4/metis-5.1.0-qxu6kpx6lej253nqomvbnferl7rzgjzj
METIS_INCLUDE_DIR="${METIS_DIR}/include"
METIS_LIBRARY_DIR="${METIS_DIR}/lib"

rm -rf build/
mkdir build
cd build

echo "Building aCG with HIP support"
echo "CMake configuration"
echo "CMAKE_HIP_FLAGS: --offload-arch=gfx942 -I${MPI_INC_DIR} -I${METIS_INCLUDE_DIR}"
echo "CMAKE_EXE_LINKER_FLAGS: -L${METIS_LIBRARY_DIR} ${PE_MPICH_GTL_DIR_amd_gfx942} ${PE_MPICH_GTL_LIBS_amd_gfx942} -Wl,-rpath,${UNWIND_LINK_DIR}:${METIS_LIBRARY_DIR}"
echo "Compilers: $(which mpicc), $(which mpicxx)"

cmake ../hip \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_C_COMPILER=mpicc \
  -DCMAKE_CXX_COMPILER=mpicxx \
  -DCMAKE_HIP_FLAGS="--offload-arch=gfx942 -I${MPI_INC_DIR} -I${METIS_INCLUDE_DIR}" \
  -DCMAKE_EXE_LINKER_FLAGS="-L${METIS_LIBRARY_DIR} ${PE_MPICH_GTL_DIR_amd_gfx942} ${PE_MPICH_GTL_LIBS_amd_gfx942} -Wl,-rpath,${UNWIND_LINK_DIR}:${METIS_LIBRARY_DIR}" \
  -DACG_ENABLE_PROFILING=ON

make

