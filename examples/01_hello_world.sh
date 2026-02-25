#!/bin/bash
# =============================================================================
# Example 1: Hello World — the simplest possible SLURM job
# Submit with:  sbatch 01_hello_world.sh
# =============================================================================

#SBATCH --job-name=hello_world
#SBATCH --output=hello_%j.out      # stdout  (%j = Job ID)
#SBATCH --error=hello_%j.err       # stderr
#SBATCH --partition=short          # change to your cluster's partition name
#SBATCH --time=00:05:00            # max wall time: 5 minutes
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=1G

echo "========================================"
echo " Hello from SLURM!"
echo "========================================"
echo "Job ID         : $SLURM_JOB_ID"
echo "Job Name       : $SLURM_JOB_NAME"
echo "Running on     : $(hostname)"
echo "Working dir    : $(pwd)"
echo "Date/Time      : $(date)"
echo "========================================"
