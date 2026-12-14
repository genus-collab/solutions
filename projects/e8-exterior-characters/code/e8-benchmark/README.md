# E8 point evaluator comparison

Run from the extracted e8-benchmark directory. The benchmark needs GCC with C++17 and unsigned 128-bit integer support. On Stanage request an interactive compute allocation before compiling. For a batch run use the supplied Slurm script from this directory.

    sbatch benchmark.slurm

For a local test with GCC, run

    g++ -std=c++17 -O3 compare.cpp -o compare
    ./compare 1000

The three supported test primes are 536870909, 536870879 and 536870869. Compile with -DMODULUS=536870879 to switch. The source assumes a prime modulus. Run with at least ten inputs. Default sample count is 100. No external weights, network, or previous coefficient tables are needed.

## What is measured

Each method starts at the same eight fundamental-character values in Brini order. Each returns all exterior coefficients from 1 to 120. The first ten points are zero, the dimensions of the fundamental representations, and the eight coordinate vectors. The rest come from mt19937 with seed 42 reduced modulo the prime. Each timing includes coordinate conversion, evaluation and collection or comparison of the output vector. One-time initialization, compilation and the separate dense check are excluded. Runs are sequential on a single core. The times vary with machine and load.

Steinberg uses a static adjoint stencil, 240 sparse matrix-vector products, reciprocal moments, and Berlekamp-Massey. It falls back to Hessenberg for exceptional points. data/roots.tsv lists simple-root coordinates in lexicographic order. The last eight basis elements are Cartan generators. The stencil rows give zero-based matrix row, column, signed coefficient and two parameter indices, with 8 denoting a constant factor of 1.

All three elliptic methods use the coordinate map and elimination system in Kumar and Shioda, Theorem 15 and Section 6, https://arxiv.org/abs/1204.1531 . Set w=v+1/v, g=4/(w-2), h^2=g^2(g+1). Divide c,d,e by h to avoid choosing a square root. After solving for these, make the first residual monic in b and reduce the other two modulo it. Write the three expressions as

    b^2+r b+z,  l b+m,  h1 b+j.

At fixed w all coefficients are polynomials in a. Eliminate a by computing

    R = Res(l j-m h1, m^2-r m l+z l^2) / Res(l,m)^2.

The denominator cancels the spurious common zeros of l and m. The remaining parameter-independent factors at each w cancel by normalizing to the identity, where the monic reciprocal reduction is (w-2)^120. This is valid at the selected nodes with nonzero normalization. The identity-subtracted polynomial has degree at most 119. Use 120 fixed nodes 11 through 130. A precomputed matrix combines interpolation with multiplication by t^120 (1+t)^8 and substitution w=-t-1/t. Add back the coefficients of (1+t)^248.

The Sylvester variant uses ordinary modular determinants. The Euclidean variant computes the same resultants by polynomial division. Batched division shares one inversion per remainder step across all w nodes using prefix products. A zero batch pivot triggers the scalar Euclidean path. A genuine singular elimination or failed normalization stops this benchmark. A production driver should use Steinberg at that point or change nodes and recompute the interpolation weights. The benchmark explicitly fails on mismatches.

## Verification scope

All 120 entries of every method are checked against Steinberg. Eight points per prime are also checked by dense modular characteristic polynomial. The identity is checked against binomial coefficients. These tests give evidence for the algorithm. They do not certify all specializations or perform the full eight-variable interpolation and CRT. Keep the Steinberg path as an independent check and fallback. The benchmark is separate from the paused production package.

## Measured local results

GCC 13.2.0 on Windows x86-64, -O3 -std=c++17. Microseconds per point over 1,000 inputs per prime, including the ten special inputs. Zero batch retries and all comparisons passed. These figures cover one run per prime and exclude Stanage queue and setup time.

| Prime | Steinberg | Batched | Euclidean | Sylvester |
|---|---:|---:|---:|---:|
| 536870909 | 657.531 | 316.237 | 631.702 | 1208.62 |
| 536870879 | 559.617 | 297.494 | 586.988 | 1083.74 |
| 536870869 | 630.122 | 303.951 | 610.543 | 1101.83 |

Stanage job guidance is at https://docs.hpc.shef.ac.uk/en/latest/hpc/scheduler/ and https://docs.hpc.shef.ac.uk/en/latest/stanage/software/apps/mathematica.html . The included single-core job loads Mathematica as requested. The benchmark itself runs entirely in C++.
