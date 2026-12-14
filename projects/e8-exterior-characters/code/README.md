# Code

| Path | What it is |
|---|---|
| `e8-production/` | The production package, exactly as run on Stanage (job 12607152). `SOURCE.sha256` lists its files; the first 16 hex digits of the hash of `SOURCE.sha256` (`d97ae13097b59188`) are the `source` field of `results/manifest.json`. See its `README.md` for submission, recovery and the certificate. |
| `e8-production/production.cpp`, `evaluators.hpp` | Kumar–Shioda and Steinberg evaluators, lower-set enumeration, Newton interpolation, checks, CRT lift and export (C++17, OpenMP) |
| `e8-production/data/` | `roots.tsv` (the 240 roots in simple-root coordinates), `stencil.tsv` (the 870 entries of the Steinberg adjoint matrix), `norm-witness.txt` (the diagonal witness of the Frobenius bound) |
| `e8-production/verify.wls` | Exact checks of the primes, the Frobenius bound and the coefficient majorant; readback of the binary tables (Mathematica 13.2) |
| `e8-production/production.slurm` | The Stanage job: compile, check, pilot (k ≤ 6), ten prime passes with checkpoints, merge, checks, archive |
| `e8-production/ExteriorCharacters.wl` | Mathematica reader for `DictFile.bin` and `SolFileE8.bin` |
| `e8-production/compare_e8.py` | Coefficient-by-coefficient comparison of two tables, in either layout (Python 3.9+, standard library) |
| `e8-benchmark/` | The benchmark package: four point evaluators compared with each other and timed, one core (C++17) |
| `results/` | The small files of the run: `verification.txt` (support and range for each k, check results), `timings.csv`, `manifest.json`, `SHA256SUMS` (covering also the two binary tables of the data release), `ExteriorCharacters.wl` |
| `logs/` | The Stanage job logs: `e8prod-12607152.log` (production) and `e8compare-12607021.out` (benchmark). The one change: the login in the results path is replaced by `<user>` |
| `comparison.csv` | The report of `compare_e8.py` against the 2019 table: 0 differences for every k |
| `e8-wedge6-20261213-174950.wls` | A check of 𝔭₆ modulo 127 by Hensel lifting from the weight systems; run before the production job, output not kept |

## Running

On Stanage, from a fresh directory under `/mnt/parscratch/users/$USER/`:

```bash
tar -xzf e8-production.tar.gz      # or copy e8-production/ from here
cd e8-production
sbatch production.slurm            # pilot (k <= 6), then the full run; about 4 minutes of computation
```

The job needs GCC 14.3.0 and Mathematica 13.2.1 (module names as on Stanage), 20 cores, 16 GB and 10 GB of scratch
disk. Locally, any GCC with C++17, OpenMP and `__int128` builds `production.cpp`; the merge step then holds about
1.5 GB (the residue and coefficient tables).

To compare a run with the 2019 table (the `E8Char` package of arXiv:1902.04380), or with the data release:

```bash
python compare_e8.py <folder of the 2019 package> <folder with DictFile.bin and SolFileE8.bin> report.csv
```

The README of `e8-production/` gives this command with the path of the 2019 package on the originator's machine; it
is left as run, since changing it would change `SOURCE.sha256`.

## Not included

- The binary tables, 0.9 GB: in the data release (see `../data/README.md`).
- The handover note of the originator, which `../drafting/README.md` describes.
