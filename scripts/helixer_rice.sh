#!/bin/bash
#SBATCH --job-name=run_helixer_rice
#SBATCH --output=helixer_rice_%j.out
#SBATCH --error=helixer_rice_%j.err
#SBATCH --partition=gpu             
#SBATCH --gres=gpu:1 			#requesting one GPU
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=4G
#SBATCH --time=02:00:00
#SBATCH -A bio250333-gpu

# ---- paths ----
GENOME="plant-orthology-pipeline/data/raw/OsativaKitaake_499_v3.0.fa.gz"
SPECIES="Osativa_kitaake"
OUTPUT="plant-orthology-pipeline/results/Okitaake_helixer.gff3"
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
