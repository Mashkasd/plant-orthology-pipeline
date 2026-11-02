#!/bin/bash
#SBATCH -A bio250333     # Allocation name
#SBATCH -t 4:00:00
#SBATCH -N 1
#SBATCH -n 6
#SBATCH --mem=64G
#SBATCH --job-name=BUSCO
#SBATCH --mail-type=FAIL,BEGIN,END
#SBATCH --error=%x-%J-%u.err
#SBATCH --output=%x-%J-%u.out

# Usage:
#   sbatch --job-name=BUSCO_Osativa run_busco.sh \
#       -s Osativa_kitaake \
#       -l poales_odb12 \
#       -g data/raw/Osativa_kitaake.fa \
#       -p data/raw/Osativa_kitaake.protein.fa.gz \
#       -H results/Osativa_kitaake_helixer.pep.fasta
#
# Options:
#   -s  Species label, used to name the output directories (required)
#   -g  Genome assembly FASTA (runs BUSCO in genome mode)
#   -p  Reference annotation protein FASTA (runs BUSCO in prot mode)
#   -H  Helixer-predicted protein FASTA (runs BUSCO in prot mode)
#   -l  BUSCO lineage, e.g. poales_odb12 (required)
#   -o  Output directory (default: results)
#   -c  CPUs (default: 6, matches #SBATCH -n)
#   -d  BUSCO download path (default: busco_downloads)
#
# At least one of -g, -p, -H must be given. Only the supplied inputs are run.

set -euo pipefail

usage() {
    sed -n '/^# Usage:/,/^# At least/p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
}

SPECIES=""
GENOME=""
PROTEIN=""
HELIXER=""
LINEAGE=""
OUTDIR="results"
CPUS=6
DOWNLOAD_PATH="busco_downloads"

while getopts "s:g:p:H:l:o:c:d:h" opt; do
    case "$opt" in
        s) SPECIES="$OPTARG" ;;
        g) GENOME="$OPTARG" ;;
        p) PROTEIN="$OPTARG" ;;
        H) HELIXER="$OPTARG" ;;
        l) LINEAGE="$OPTARG" ;;
        o) OUTDIR="$OPTARG" ;;
        c) CPUS="$OPTARG" ;;
        d) DOWNLOAD_PATH="$OPTARG" ;;
        h|*) usage ;;
    esac
done

if [[ -z "$SPECIES" ]]; then
    echo "ERROR: -s <species> is required" >&2
    usage
fi
if [[ -z "$LINEAGE" ]]; then
    echo "ERROR: -l <lineage> is required (e.g. poales_odb12)" >&2
    usage
fi
if [[ -z "$GENOME" && -z "$PROTEIN" && -z "$HELIXER" ]]; then
    echo "ERROR: provide at least one of -g, -p, -H" >&2
    usage
fi

# Check inputs exist before loading anything
for f in "$GENOME" "$PROTEIN" "$HELIXER"; do
    if [[ -n "$f" && ! -f "$f" ]]; then
        echo "ERROR: input file not found: $f" >&2
        exit 1
    fi
done

module --force purge
ml biocontainers busco

# This is required for eukaryotic genomes
export AUGUSTUS_CONFIG_PATH=$RCAC_SCRATCH/augustus/config

mkdir -p "$OUTDIR"

run_busco() {
    local input="$1" mode="$2" outname="$3" label="$4"
    busco \
        -i "$input" \
        -c "$CPUS" \
        -o "$OUTDIR/$outname" \
        -m "$mode" \
        -l "$LINEAGE" \
        --offline \
        --download_path "$DOWNLOAD_PATH" \
        -f
    echo "$label DONE"
}

if [[ -n "$HELIXER" ]]; then
    run_busco "$HELIXER" prot "${SPECIES}_helixer_busco" "Helixer predicted proteins"
fi

if [[ -n "$GENOME" ]]; then
    run_busco "$GENOME" genome "${SPECIES}_genome_busco" "Genome assembly"
fi

if [[ -n "$PROTEIN" ]]; then
    run_busco "$PROTEIN" prot "${SPECIES}_protein_busco" "Genome annotation"
fi

echo "All BUSCO runs for $SPECIES finished"
