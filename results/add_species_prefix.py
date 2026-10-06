#!/usr/bin/env python3
"""
add_species_prefix.py

Adds a species prefix to gene/mRNA IDs consistently across a Helixer
GFF3 file, CDS FASTA, and protein FASTA, so IDs stay linked across
all three outputs (e.g. gene1 -> Bdis_gene1, mRNA1 -> Bdis_mRNA1).

Assumes Helixer's default ID scheme: geneN, mRNAN (sequential integers).
Matches whole tokens only (word boundaries) so it won't clobber
substrings inside other identifiers.

Usage:
    python add_species_prefix.py \
        --species Bdis \
        --gff3 Bd21-3_helixer_v1.0.gff3 \
        --cds Bd21-3_helixer_v1.0.cds.fasta \
        --pep Bd21-3_helixer_v1.0.pep.fasta \
        --outdir renamed/
"""

import argparse
import re
from pathlib import Path


def parse_args():
    p = argparse.ArgumentParser(description="Add species prefix to gene/mRNA IDs across GFF3 + FASTA files.")
    p.add_argument("--species", required=True, help="Short species tag, e.g. Athal, Osat, Sbic, Bdis")
    p.add_argument("--gff3", type=Path, required=True)
    p.add_argument("--cds", type=Path, required=True)
    p.add_argument("--pep", type=Path, required=True)
    p.add_argument("--outdir", type=Path, required=True)
    return p.parse_args()


def build_patterns(species: str):
    # Word-boundary match on gene<digits> and mRNA<digits> so we don't
    # accidentally touch substrings inside other tokens.
    gene_pat = re.compile(r"\bgene(\d+)\b")
    mrna_pat = re.compile(r"\bmRNA(\d+)\b")
    gene_repl = rf"{species}_gene\1"
    mrna_repl = rf"{species}_mRNA\1"
    return gene_pat, gene_repl, mrna_pat, mrna_repl


def rename_file(in_path: Path, out_path: Path, gene_pat, gene_repl, mrna_pat, mrna_repl):
    n_gene, n_mrna = 0, 0
    with open(in_path) as fin, open(out_path, "w") as fout:
        for line in fin:
            new_line, ng = gene_pat.subn(gene_repl, line)
            n_gene += ng
            new_line, nm = mrna_pat.subn(mrna_repl, new_line)
            n_mrna += nm
            fout.write(new_line)
    return n_gene, n_mrna


def main():
    args = parse_args()
    args.outdir.mkdir(parents=True, exist_ok=True)

    gene_pat, gene_repl, mrna_pat, mrna_repl = build_patterns(args.species)

    for label, in_path in [("GFF3", args.gff3), ("CDS", args.cds), ("PEP", args.pep)]:
        out_path = args.outdir / f"{in_path.stem}.renamed{in_path.suffix}"
        n_gene, n_mrna = rename_file(in_path, out_path, gene_pat, gene_repl, mrna_pat, mrna_repl)
        print(f"[{label}] {in_path.name} -> {out_path}")
        print(f"    gene IDs replaced: {n_gene}, mRNA IDs replaced: {n_mrna}")

    print(f"\nDone. Renamed files written to: {args.outdir}/")


if __name__ == "__main__":
    main()
