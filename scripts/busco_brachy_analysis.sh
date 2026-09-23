#!/bin/bash
#SBATCH -A bio250333     # Allocation name 
#SBATCH -t 2:00:00
#SBATCH -N 1
#SBATCH -n 6
#SBATCH --mem=64G
#SBATCH --job-name=BUSCO_Brachy
#SBATCH --mail-type=FAIL,BEGIN,END
#SBATCH --error=%x-%J-%u.err
#SBATCH --output=%x-%J-%u.out

module --force purge
ml biocontainers busco


## This is required for eukaryotic genomes
export AUGUSTUS_CONFIG_PATH=$RCAC_SCRATCH/augustus/config

busco \
    -i results/Bd21-3_helixer_v1.0.pep.fasta \
    -c 6 \
    -o results/BdistachyonBd21_3_busco \
    -m prot \
    -l poales_odb12 \
    --offline \
    --download_path busco_downloads \
    -f
echo "Helixer predicted proteins DONE"

busco \
    -i data/raw/BdistachyonBd21_3_537_v1.0.fa \
    -c 6 \
    -o results/BdistachyonBd21_3_busco \
    -m genome \
    -l poales_odb12 \
    --offline \
    --download_path busco_downloads \
    -f
echo "genome assembly DONE"

busco \
    -i data/raw/BdistachyonBd21_3_537_v1.2.protein.fa.gz \
    -c 6 \
    -o results/BdistachyonBd21_3_protein_busco \
    -m prot \
    -l poales_odb12 \
    --offline \
    --download_path busco_downloads \
    -f
echo "genome annotation DONE"
