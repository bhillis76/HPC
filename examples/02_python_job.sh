#!/bin/bash
# =============================================================================
# Example 2: Running a Python script
# Submit with:  sbatch 02_python_job.sh
# =============================================================================

#SBATCH --job-name=python_analysis
#SBATCH --output=logs/python_%j.out
#SBATCH --error=logs/python_%j.err
#SBATCH --partition=short
#SBATCH --time=02:00:00            # 2 hours
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=your_email@example.com

# --------------------------------------------------------------------------
# Setup
# --------------------------------------------------------------------------
mkdir -p logs                      # ensure log directory exists

echo "Job started: $(date)"
echo "Node: $(hostname)"

# Load the Python module (adjust version for your cluster)
module purge                       # start from a clean module state
module load python/3.11

# Optionally activate a virtual environment
# source /path/to/venv/bin/activate

# Print environment info for reproducibility
echo "Python: $(python --version)"
echo "Working dir: $(pwd)"

# --------------------------------------------------------------------------
# Run the actual work
# --------------------------------------------------------------------------
# Pass the number of available CPUs to your script via an argument or env var
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK

python my_analysis.py \
    --input  data/input.csv \
    --output results/output.csv \
    --threads $SLURM_CPUS_PER_TASK

# --------------------------------------------------------------------------
# Wrap up
# --------------------------------------------------------------------------
echo "Job finished: $(date)"
