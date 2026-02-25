#!/bin/bash
# =============================================================================
# Example 4: MPI job — many processes across multiple nodes
# Submit with:  sbatch 04_mpi_job.sh
# =============================================================================

#SBATCH --job-name=mpi_job
#SBATCH --output=logs/mpi_%j.out
#SBATCH --error=logs/mpi_%j.err
#SBATCH --partition=regular
#SBATCH --time=08:00:00
#SBATCH --nodes=4                  # 4 compute nodes
#SBATCH --ntasks-per-node=32       # 32 MPI ranks per node = 128 ranks total
#SBATCH --cpus-per-task=1          # 1 CPU per MPI rank (pure MPI)
#SBATCH --mem-per-cpu=2G           # 2 GB per CPU = 64 GB per node

mkdir -p logs

echo "MPI job starting: $(date)"
echo "Nodes: $SLURM_NODELIST"
echo "Total MPI ranks: $SLURM_NTASKS"

module purge
module load openmpi/4.1
module load gcc/12.2

# srun is the SLURM-native launcher — preferred over mpirun on most clusters
srun ./my_mpi_program --input data/input.dat --output results/

echo "MPI job finished: $(date)"
