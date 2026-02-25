#!/bin/bash
# =============================================================================
# Example 3: Multi-threaded (OpenMP) job — single node, many cores
# Submit with:  sbatch 03_openmp_job.sh
# =============================================================================

#SBATCH --job-name=openmp_job
#SBATCH --output=logs/openmp_%j.out
#SBATCH --error=logs/openmp_%j.err
#SBATCH --partition=short
#SBATCH --time=04:00:00
#SBATCH --nodes=1                  # OpenMP runs on ONE node only
#SBATCH --ntasks=1                 # ONE process
#SBATCH --cpus-per-task=16         # 16 threads/cores for that process
#SBATCH --mem=32G

mkdir -p logs

# CRITICAL: tell OpenMP how many threads to use
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK

echo "Running with $OMP_NUM_THREADS OpenMP threads on $(hostname)"

module purge
module load gcc/12.2

# Compile if needed (or skip if binary already exists)
# gcc -O2 -fopenmp -o my_openmp_program my_openmp_program.c

./my_openmp_program

echo "Done: $(date)"
