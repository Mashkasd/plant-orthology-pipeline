#!/bin/bash
#SBATCH --job-name=run_helixer_brachy
#SBATCH --output=helixer_brachy_%j.out
#SBATCH --error=helixer_brachy_%j.err
#SBATCH --partition=gpu             
#SBATCH --gres=gpu:1 			#requesting one GPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=4G
#SBATCH --time=00:45:00
#SBATCH -A bio250333-gpu

# ---- paths ----
GENOME="plant-orthology-pipeline/data/raw/BdistachyonBd21_3_537_v1.0.fa.gz"
SPECIES="BdistachyonBd21_3"
OUTPUT="plant-orthology-pipeline/results/Bd21-3.gff3"
SIF="helixer-docker_latest.sif"

# ---- run Helixer ----
apptainer exec \
    --bind "${RCAC_SCRATCH}" \
    --nv "${SIF}" \
    Helixer.py \
    --lineage land_plant \
    --fasta-path "${GENOME}" \
    --species "${SPECIES}" \
    --gff-output-path "${OUTPUT}"

echo "Done. Output written to ${OUTPUT}"
