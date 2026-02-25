#!/bin/bash
# =============================================================================
# Example 6: Job Array — run the same script 50 times with different inputs
# Submit with:  sbatch 06_job_array.sh
#
# This is the preferred way to run many similar jobs (parameter sweeps,
# processing a list of files, etc.) instead of submitting them one by one.
# =============================================================================

#SBATCH --job-name=array_sweep
#SBATCH --output=logs/array_%A_%a.out  # %A = master job ID, %a = array index
#SBATCH --error=logs/array_%A_%a.err
#SBATCH --partition=short
#SBATCH --time=01:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --array=1-50               # submit 50 tasks (indices 1..50)
# Limit concurrency — at most 10 tasks running simultaneously:
# #SBATCH --array=1-50%10

mkdir -p logs results

# Each task knows its own index via $SLURM_ARRAY_TASK_ID
IDX=$SLURM_ARRAY_TASK_ID
echo "Array task $IDX of $SLURM_ARRAY_TASK_COUNT starting on $(hostname)"

# ------------------------------------------------------------------
# Pattern A: index selects a parameter value
# ------------------------------------------------------------------
LEARNING_RATE=$(python -c "print(10 ** (-$IDX / 10))")
echo "Learning rate: $LEARNING_RATE"
# python train.py --lr $LEARNING_RATE --output results/run_${IDX}/

# ------------------------------------------------------------------
# Pattern B: index selects a line from a parameter file
# Each line in params.txt is one set of arguments
# ------------------------------------------------------------------
# PARAMS=$(sed -n "${IDX}p" params.txt)
# echo "Parameters: $PARAMS"
# python run.py $PARAMS

# ------------------------------------------------------------------
# Pattern C: index selects an input file from a list
# ------------------------------------------------------------------
# FILES=(data/*.txt)                     # bash array of all .txt files
# FILE=${FILES[$((IDX - 1))]}            # 1-indexed -> 0-indexed
# echo "Processing: $FILE"
# python process.py "$FILE" --output results/$(basename $FILE .txt)_result.txt

echo "Task $IDX done: $(date)"
