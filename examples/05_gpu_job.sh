#!/bin/bash
# =============================================================================
# Example 5: GPU job (e.g., PyTorch / TensorFlow deep learning)
# Submit with:  sbatch 05_gpu_job.sh
# =============================================================================

#SBATCH --job-name=gpu_training
#SBATCH --output=logs/gpu_%j.out
#SBATCH --error=logs/gpu_%j.err
#SBATCH --partition=gpu            # GPU-enabled partition
#SBATCH --time=24:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8         # CPU workers for data loading
#SBATCH --mem=64G
#SBATCH --gres=gpu:1              # request 1 GPU (any type)
# To request a specific GPU type:
# #SBATCH --gres=gpu:a100:1

mkdir -p logs

echo "GPU job starting: $(date)"
echo "Node: $(hostname)"

module purge
module load cuda/12.1
module load python/3.11

# Activate your virtual environment (which has PyTorch installed)
source /path/to/venv/bin/activate

# Show which GPU was assigned
nvidia-smi

# Run training
python train.py \
    --epochs 100 \
    --batch-size 256 \
    --num-workers $SLURM_CPUS_PER_TASK \
    --output checkpoints/

echo "GPU job finished: $(date)"
