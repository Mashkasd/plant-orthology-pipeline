#!/bin/bash
#SBATCH -A bio250333     # Allocation name 
#SBATCH -t 1:00:00
#SBATCH -N 1
#SBATCH -n 6
#SBATCH --mem=64G
#SBATCH --job-name=REF_BUSCO
#SBATCH --mail-type=FAIL,BEGIN,END
#SBATCH --error=%x-%J-%u.err
#SBATCH --output=%x-%J-%u.out

module --force purge
ml biocontainers busco


## This is required for eukaryotic genomes
export AUGUSTUS_CONFIG_PATH=$RCAC_SCRATCH/augustus/config

busco \
    -i data/raw/Arabidopsis_thaliana.simple.fa \
    -c 6 \
    -o results/Arabidopsis_thaliana.simple.reference_busco \
    -m genome \
    -l brassicales_odb12 \
    --offline \
    --download_path busco_downloads \
    -f
