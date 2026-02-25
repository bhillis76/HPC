#!/bin/bash
# =============================================================================
# Example 7: Job Dependency Pipeline
#
# This SUBMISSION SCRIPT (not a job itself) chains three jobs together:
#   preprocess -> analysis -> postprocess
#
# Run this script directly on the login node:
#   bash 07_job_dependency_pipeline.sh
# =============================================================================

set -euo pipefail   # exit on error, treat unset vars as errors

# ---------- Step 1: Preprocessing ----------
JID1=$(sbatch --parsable <<'EOF'
#!/bin/bash
#SBATCH --job-name=preprocess
#SBATCH --output=logs/step1_%j.out
#SBATCH --error=logs/step1_%j.err
#SBATCH --partition=short
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

mkdir -p logs results

echo "Step 1 - Preprocessing started: $(date)"
module load python/3.11
python preprocess.py --input raw_data/ --output results/preprocessed/
echo "Step 1 - Preprocessing done: $(date)"
EOF
)
echo "Submitted Step 1 (preprocess) as job $JID1"

# ---------- Step 2: Analysis (runs only if Step 1 succeeds) ----------
JID2=$(sbatch --parsable --dependency=afterok:$JID1 <<'EOF'
#!/bin/bash
#SBATCH --job-name=analysis
#SBATCH --output=logs/step2_%j.out
#SBATCH --error=logs/step2_%j.err
#SBATCH --partition=short
#SBATCH --time=04:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G

echo "Step 2 - Analysis started: $(date)"
module load python/3.11
python analysis.py --input results/preprocessed/ --output results/analysis/
echo "Step 2 - Analysis done: $(date)"
EOF
)
echo "Submitted Step 2 (analysis) as job $JID2 (depends on $JID1)"

# ---------- Step 3: Postprocessing (runs only if Step 2 succeeds) ----------
JID3=$(sbatch --parsable --dependency=afterok:$JID2 <<'EOF'
#!/bin/bash
#SBATCH --job-name=postprocess
#SBATCH --output=logs/step3_%j.out
#SBATCH --error=logs/step3_%j.err
#SBATCH --partition=short
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G

echo "Step 3 - Postprocessing started: $(date)"
module load python/3.11
python postprocess.py --input results/analysis/ --output results/final/
echo "Step 3 - Postprocessing done: $(date)"
EOF
)
echo "Submitted Step 3 (postprocess) as job $JID3 (depends on $JID2)"

echo ""
echo "Pipeline summary:"
echo "  $JID1 (preprocess)  -->  $JID2 (analysis)  -->  $JID3 (postprocess)"
echo ""
echo "Monitor with:  squeue -u $USER"
