#!/bin/bash
#SBATCH --job-name=e8compare
#SBATCH --partition=sheffield
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:15:00
#SBATCH --output=e8compare-%j.out

set -eo pipefail
module load GCC/14.3.0
module load Mathematica/13.2.1
set -u
cd "$SLURM_SUBMIT_DIR"
module list
g++ --version
for prime in 536870909 536870879 536870869
do
    exe="$TMPDIR/e8-compare-$prime"
    g++ -O3 -std=c++17 -DMODULUS="$prime" compare.cpp -o "$exe"
    "$exe" 1000
done
