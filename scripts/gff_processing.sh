#!/bin/bash
# Sanitize, standardize and extract CDS/PEP from a Helixer GFF3.
# Usage: ./gff_processing.sh <species_prefix> <helixer.gff3> <reference_genome.fasta>
#   -o OUTDIR  directory for all output files (created if missing). Default: current directory.

# To omit some steps (lines 1-100): sed '1,100d' gff_processing.sh | bash -s -- species in.gff3 ref.fa



#fail and exit script if any command fails
set -eo pipefail

outdir="."

while getopts ":o:" opt; do
    case "$opt" in
        o) outdir=$OPTARG ;;
        :) echo "ERROR: option -$OPTARG requires an argument" >&2; exit 1 ;;
        \?) echo "ERROR: unknown option -$OPTARG" >&2; exit 1 ;;
    esac
done
shift $((OPTIND - 1))


if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <species_prefix> <helixer.gff3> <reference_genome.fasta>" >&2
    exit 1
fi

species_helixer=$1
gff3_file=$2
reference=$3


mkdir -p "${outdir}"
out="${outdir}/${species_helixer}"
 
for f in "${gff3_file}" "${reference}"; do
    [ -f "$f" ] || { echo "ERROR: file not found: $f" >&2; exit 1; }
done

ml conda
# Automatically hooks into shell's conda configuration
eval "$(conda shell.bash hook)"

conda activate gt_env

ml biocontainers
ml agat
ml cufflinks #gffread



gt gff3 \
	-sort \
	-tidy \
	-setsource "helixer" \
	-force -o ${out}_gt.gff3 \
	${gff3_file}
echo "file sanitized with gt"

agat_convert_sp_gxf2gxf.pl \
	-g ${out}_gt.gff3 \
	-o ${out}_v1.0.gff3
echo "file standardized with agat"

gffread ${out}_v1.0.gff3 \
	-g ${reference} \
	-x ${out}_v1.0.cds.fasta \
	-y ${out}_v1.0.pep.fasta
echo "extracted CDS and PEP sequences"


