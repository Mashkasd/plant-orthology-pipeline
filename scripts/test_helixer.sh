#!/bin/bash
#SBATCH --job-name=test_helixer_arabidopsis
#SBATCH --output=test_helixer_arabidopsis_%j.out
#SBATCH --error=test_helixer_arabidopsis_%j.err
#SBATCH --partition=gpu-debug              #fast test job
#SBATCH --gres=gpu:1 			#requesting one GPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=00:10:00			#fast test job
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
