# Data

## The tables

The result of the computation is two binary files, too large for this repository. They are in release
[`solutions/e8-exterior-characters/v1`](https://github.com/genus-collab/data/releases/tag/solutions/e8-exterior-characters/v1)
of [genus-collab/data](https://github.com/genus-collab/data), with checksums in
[`projects/solutions/e8-exterior-characters/`](https://github.com/genus-collab/data/tree/main/projects/solutions/e8-exterior-characters)
there.

| File | Size | Contents |
|---|---|---|
| `DictFile.bin` | 7 600 616 bytes | the 950 077 exponents ι of the support, rows of 8 unsigned bytes |
| `SolFileE8.bin` | 912 073 920 bytes | 120 consecutive rows (k = 1, …, 120) of 950 077 signed little-endian 64-bit coefficients N^(k)_ι, in the order of `DictFile.bin` |

Both are in the asset `e8-tables.tar.xz` (145 MB), whose members carry the prefix `results/`, so it unpacks in `../code/`:

```bash
gh release download solutions/e8-exterior-characters/v1 -R genus-collab/data -D dl
cd <project>/code && tar -xJf <path>/dl/e8-tables.tar.xz
cd results && sha256sum -c SHA256SUMS
```

Their sha256 sums are in `../code/results/SHA256SUMS`. Then
`../code/results/ExteriorCharacters.wl` reads them in Mathematica:

```mathematica
Get["<path>/code/results/ExteriorCharacters.wl"];   (* opens the tables in its own folder *)
ExteriorCharacter[6]                                  (* the polynomial p_6 in x[1], ..., x[8] *)
ExteriorCoefficient[120, {2, 0, 1, 0, 0, 3, 1, 0}]    (* one coefficient *)
```

Variables are numbered as in arXiv:1902.04380 (Dynkin diagram 1–2–3–4–5–6–7 with 8 attached to 3; x[7] is the
character of the adjoint representation).
