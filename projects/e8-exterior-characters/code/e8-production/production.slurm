#!/bin/bash
#SBATCH --job-name=e8prod
#SBATCH --partition=sheffield
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=20
#SBATCH --mem=16G
#SBATCH --time=01:00:00
#SBATCH --output=e8prod-%j.log
set -eo pipefail
module load GCC/14.3.0
module load Mathematica/13.2.1
set -u
cd "$SLURM_SUBMIT_DIR"
module list
export OMP_NUM_THREADS="$SLURM_CPUS_PER_TASK"
export OMP_DYNAMIC=FALSE
export OMP_STACKSIZE=16M
export MKL_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
exec 9>.run.lock
flock -n 9 || { echo 'Another run holds the package lock'; exit 1; }
sha256sum -c SOURCE.sha256
exe="$TMPDIR/e8-production"
g++ -O3 -std=c++17 -fopenmp production.cpp -o "$exe"
run_check() {
    E8_CHECK_FOLDER="$1" math -script verify.wls | tee "$TMPDIR/e8-check.log"
    grep -q E8_CHECK_OK "$TMPDIR/e8-check.log"
}
run_check ""
version=$(sha256sum SOURCE.sha256 | cut -c1-16)
run_stage() {
    local k="$1" target="$2" folder idx part tmp
    folder="checkpoints/$version/$k"
    mkdir -p "$folder"
    for idx in {0..9}; do
        part="$folder/$idx"
        mkdir -p "$part"
        if [[ -f "$part/complete.sha256" ]] && (cd "$part" && sha256sum --quiet -c complete.sha256); then
            echo "Reusing degree $k pass $idx"
            continue
        fi
        echo "$(date -Is) degree $k pass $idx"
        "$exe" sample "$k" "$part" "$idx"
        (cd "$part" && sha256sum residue.bin timing.csv > hashes.tmp && mv hashes.tmp complete.sha256)
        cat "$part/timing.csv"
    done
    tmp="$folder/export-$SLURM_JOB_ID-$RANDOM"
    mkdir "$tmp"
    "$exe" merge "$k" "$folder" "$tmp"
    cp ExteriorCharacters.wl "$tmp/"
    run_check "$tmp"
    echo "Coefficient certificate passed. Bound < 2^266. CRT modulus > 2^267." >> "$tmp/verification.txt"
    echo "{\"degrees\":$k,\"format\":\"degree-major int64 little-endian\",\"exponents\":\"8 uint8 per row\",\"job\":\"$SLURM_JOB_ID\",\"source\":\"$version\"}" > "$tmp/manifest.json"
    (cd "$tmp" && sha256sum *.bin *.wl *.csv *.txt *.json > SHA256SUMS)
    mv -T "$tmp" "$target"
}
if [[ -e results ]]; then echo 'results already exists. Use a fresh directory for another run.'; exit 1; fi
run_stage 6 "pilot-$SLURM_JOB_ID-$RANDOM"
if [[ "${1:-full}" == pilot ]]; then echo 'PILOT COMPLETE'; exit 0; fi
run_stage 120 results
tar -czf "e8-results-$SLURM_JOB_ID.tar.gz" results
sha256sum "e8-results-$SLURM_JOB_ID.tar.gz" > "e8-results-$SLURM_JOB_ID.tar.gz.sha256"
echo "COMPLETE $PWD/results"

