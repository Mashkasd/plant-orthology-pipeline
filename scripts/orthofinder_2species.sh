#!/bin/bash
#SBATCH --job-name=orthofinder_2species
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=orthofinder_2species%j.out
#SBATCH --error=orthofinder_2species%j.err

source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate of3_env

orthofinder -f results/proteomes/ -t $SLURM_CPUS_PER_TASK
