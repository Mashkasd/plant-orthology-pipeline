#!/bin/bash
#SBATCH --job-name=run_helixer_sorghum
#SBATCH --output=helixer_sorghum_%j.out
#SBATCH --error=helixer_sorghum_%j.err
#SBATCH --partition=gpu             
#SBATCH --gres=gpu:1 			#requesting one GPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --time=02:00:00
#SBATCH -A bio250333-gpu

# ---- paths ----
GENOME="plant-orthology-pipeline/data/raw/SbicolorRTx430_552_v2.0.fa.gz"
SPECIES="Sorghum_bicolor"
OUTPUT="plant-orthology-pipeline/results/Sorghum_helixer.gff3"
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
