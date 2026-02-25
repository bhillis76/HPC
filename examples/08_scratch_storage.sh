#!/bin/bash
# =============================================================================
# Example 8: Using Scratch Storage for I/O-intensive jobs
#
# Most clusters provide a fast, parallel scratch filesystem for temporary files.
# Writing large files to your home directory ($HOME) is slow and can fill quotas.
# Always use $SCRATCH (or /scratch/$USER, /tmp, etc.) for intermediate data.
# =============================================================================

#SBATCH --job-name=scratch_io
#SBATCH --output=logs/scratch_%j.out
#SBATCH --error=logs/scratch_%j.err
#SBATCH --partition=short
#SBATCH --time=02:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G

# --------------------------------------------------------------------------
# Set up scratch directory
# Adjust the path to match your cluster's scratch location.
# Common paths: $SCRATCH, /scratch/$USER, /tmp, $TMPDIR
# --------------------------------------------------------------------------
SCRATCH_DIR=${SCRATCH:-/tmp}         # fallback to /tmp if $SCRATCH unset
JOB_SCRATCH=$SCRATCH_DIR/$SLURM_JOB_ID

mkdir -p $JOB_SCRATCH
echo "Using scratch: $JOB_SCRATCH"

# --------------------------------------------------------------------------
# Copy input data to scratch (fast local access during the job)
# --------------------------------------------------------------------------
echo "Copying input data to scratch..."
cp -r $SLURM_SUBMIT_DIR/data/large_input.dat $JOB_SCRATCH/

module load python/3.11

# --------------------------------------------------------------------------
# Run computation, reading and writing from scratch
# --------------------------------------------------------------------------
python my_io_heavy_job.py \
    --input  $JOB_SCRATCH/large_input.dat \
    --output $JOB_SCRATCH/output.dat

# --------------------------------------------------------------------------
# Copy results back to your project directory
# --------------------------------------------------------------------------
RESULTS_DIR=$SLURM_SUBMIT_DIR/results
mkdir -p $RESULTS_DIR

echo "Copying results back..."
cp $JOB_SCRATCH/output.dat $RESULTS_DIR/output_${SLURM_JOB_ID}.dat

# --------------------------------------------------------------------------
# Clean up scratch (important — do not leave large files behind)
# --------------------------------------------------------------------------
rm -rf $JOB_SCRATCH
echo "Scratch cleaned up."
echo "Job done: $(date)"
