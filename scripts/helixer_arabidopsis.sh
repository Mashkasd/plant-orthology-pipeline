#!/bin/bash
#SBATCH --job-name=run_helixer_arabidopsis
#SBATCH --output=test_helixer_arabidopsis_%j.out
#SBATCH --error=test_helixer_arabidopsis_%j.err
#SBATCH --partition=gpu             
#SBATCH --gres=gpu:1 			#requesting one GPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=02:00:00
#SBATCH -A bio250333-gpu

# ---- paths ----
GENOME="plant-orthology-pipeline/data/raw/Arabidopsis_thaliana.simple.fa.gz"
SPECIES="Arabidopsis_thaliana"
OUTPUT="plant-orthology-pipeline/results/Athal-helixer.gff3"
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
