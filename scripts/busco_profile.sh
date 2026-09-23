#!/bin/bash
#SBATCH -A bio250333     # Allocation name 
#SBATCH -t 00:30:00
#SBATCH -N 1
#SBATCH -n 6
#SBATCH --mem=4G
#SBATCH --job-name=BUSCO
#SBATCH --mail-type=FAIL,BEGIN,END
#SBATCH --error=%x-%J-%u.err
#SBATCH --output=%x-%J-%u.out

module --force purge
ml biocontainers busco


## This is required for eukaryotic genomes
export AUGUSTUS_CONFIG_PATH=$RCAC_SCRATCH/augustus/config


busco \
    -i data/raw/Arabidopsis_thaliana.TAIR10.pep.all.fa \
    -c 6 \
    -o results/Arabidopsis_thaliana.TAIR10.pep_busco  \
    -m prot \
    -l brassicales_odb12 \
    --offline \
    --download_path busco_downloads \
    -f
