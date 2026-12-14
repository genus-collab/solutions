# E8 exterior characters 1 through 120

## Submit on Stanage

Use a new directory on parscratch. Copy e8-production.tar.gz into your Stanage home directory first. From the login shell run

    cd /mnt/parscratch/users/$USER
    tar -xzf "$HOME/e8-production.tar.gz"
    cd e8-production
    sbatch production.slurm
    squeue -u "$USER"

The command above runs both a six-degree pilot and the full calculation. For a pilot alone use sbatch --cpus-per-task=2 production.slurm pilot. After a successful pilot-only job submit the default command to run production. Follow progress with tail -f e8prod-JOBID.log, replacing JOBID. Inspect job accounting with

    sacct -j JOBID --format=JobID,State,Elapsed,AllocCPUS,MaxRSS,ExitCode

The single CPU job requests one node, one task, 20 threads, 16 GiB and one hour. Reserve 10 GB of shared disk. Each of ten prime passes uses the allocated threads for sampling and interpolation. The passes run sequentially, with a checksum after each. A single headless Mathematica kernel runs the certificate and readback checks using math -script. GCC 14.3.0 builds the OpenMP kernel in job-local scratch. The same job creates the final archive. No additional data or notebooks are required. The account and QoS are the site's standard defaults. SLURM syntax and module names follow https://docs.hpc.shef.ac.uk/en/latest/hpc/scheduler/ and https://docs.hpc.shef.ac.uk/en/latest/stanage/software/apps/mathematica.html .

## Recovery and results

The final log line should say COMPLETE and give the results path. E8_CHECK_OK marks one Wolfram check only. If interrupted before results appears, resubmit from the same directory. To allow more time use sbatch --time=02:00:00 production.slurm. Checksummed complete prime passes are reused. An interrupted prime restarts. Each run writes a small pilot directory. Keep the package source, SOURCE.sha256 and checkpoints together. The script refuses to overwrite existing results. If only archiving failed, from an interactive compute allocation in the same folder use

    cd results
    sha256sum -c SHA256SUMS
    cd ..
    tar -czf e8-results-recovered.tar.gz results
    sha256sum e8-results-recovered.tar.gz > e8-results-recovered.tar.gz.sha256

In Windows PowerShell use your own Sheffield username and job ID. Run from the local working directory with compare_e8.py available (it is included in this package). Use a fresh destination if results already exists.

    $userName = 'YOUR_USERNAME'
    $jobId = 'JOBID'
    $remote = "${userName}@stanage.shef.ac.uk:/mnt/parscratch/users/$userName/e8-production"
    $archive = "e8-results-$jobId.tar.gz"
    scp "$remote/$archive" .
    scp "$remote/$archive.sha256" .
    scp "$remote/compare_e8.py" .
    $expected = ((Get-Content "$archive.sha256" -Raw).Trim() -split '\s+')[0]
    if ((Get-FileHash $archive -Algorithm SHA256).Hash -ne $expected) { throw 'Checksum mismatch' }
    if (Test-Path results) { throw 'Choose a fresh destination' }
    tar.exe -xzf $archive
    if ($LASTEXITCODE -ne 0) { throw 'Extraction failed' }
    python compare_e8.py 'G:\My Drive\Projects\Old\E8Char\package' results comparison.csv

The report path must be new. PASS means equality as integer polynomials including implicit zeros. The full dictionary contains 950077 exponent rows in Brini order (8 unsigned bytes each). SolFileE8.bin stores 120 consecutive rows of 950077 signed little-endian 64-bit coefficients. Expect 7600616 and 912073920 bytes respectively. The old dictionary may be smaller and differently ordered. In Mathematica load results/ExteriorCharacters.wl by absolute path with Get, then use ExteriorCharacter[6] or ExteriorCoefficient[120,{2,0,1,0,0,3,1,0}]. Large expanded symbolic expressions need additional memory.

## Computation and confidence checks

The elliptic-surface resultant follows Kumar and Shioda, theorem 15 and section 6, https://arxiv.org/abs/1204.1531 . It uses 120 reciprocal nodes and identity normalization. Failed batch pivots retry scalar elimination. Singular scalar eliminations fall back to the Steinberg adjoint matrix. All axes are converted to Newton form before the monomial conversion. The common grid uses the highest root-coordinate sums for the requested exterior degree. The full run uses the 2 rho bound of https://arxiv.org/abs/1902.04380 . Each prime and the reconstructed table are checked at the dimension tuple and against a dense Steinberg characteristic polynomial at a separate point. These are spot checks on the evaluator and interpolation.

The integer uniqueness bound is independent of the old archive. On the unit character polytorus the eight section parameters have absolute bounds (3,12,40,21,10,5,2,7) by expansion of parameters(). Each stencil row lists matrix row, column, signed coefficient and two zero-based parameter indices, with 8 denoting 1. For entry majorants M and witness u, the squared Frobenius norm after conjugation by diag(sqrt(u)) is bounded by sum M_ij^2 u_j/u_i < 536. Schur triangularization bounds the sum of squared eigenvalue moduli by this. Remove the eight ones and group reciprocal pairs. The mean of the 120 quantities |r|+1/|r| is at most sqrt((536-8+240)/120) < 2.53. Maclaurin's inequalities therefore give the coefficient majorant (1+t)^8(1+2.53t+t^2)^120. Cauchy's estimate bounds each integer character coefficient by its largest coefficient, below 2^266. verify.wls checks these inequalities with exact arithmetic. Three primes determine a candidate if it fits int64. The remaining seven verify it with joint modulus above 2^267. Any overflow or disagreement stops the export. This certifies CRT uniqueness assuming correct residues.

Local checks used Windows GCC 13.2, a full ten-prime pilot through degree six and a separate synthetic full-grid interpolation test. The production job, its Mathematica checks and actual full coefficient set require validation on Stanage. The previously run benchmark used a compile-time prime. This production build uses a runtime prime, so timing may differ.

