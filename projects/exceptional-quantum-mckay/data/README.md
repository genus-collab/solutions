# Data

Plain-text formats only (CSV, JSON or similar). Each table needs a header or a
companion `*.md` file stating conventions, normalisations and how it was computed.
Tables of general interest should also be contributed to the `atlas` repo, with
provenance linking back to this project.

## Where the data of this project are

The data stay next to the code that produced and reads them, in `../code/`, in the layout of the original project
folder (Mathematica `InputForm` and `.mx` files, plain-text logs and reports). The small inputs are in git:
`../code/scripts/data/` (the group data and curve data of Sections 13–15), `../code/roots/` (weight systems of E8),
`../code/CurveE7.nb`, `../code/E8SpecCurve.nb`, `../code/Jcache-MU6.mx`. Conventions and formats: the READMEs of
`../code/scripts/` and of each package.

## Large files: genus-collab/data

Too large for this repository, in release
[`solutions/exceptional-quantum-mckay/v1`](https://github.com/genus-collab/data/releases/tag/solutions/exceptional-quantum-mckay/v1)
of [genus-collab/data](https://github.com/genus-collab/data), with checksums and member lists in
[`projects/solutions/exceptional-quantum-mckay/`](https://github.com/genus-collab/data/tree/main/projects/solutions/exceptional-quantum-mckay)
there. Every asset unpacks into `../code/` (its members carry their paths from there):

| Asset | Size | Contents |
|---|---|---|
| `e8-inputs.tar.xz` | 142 MB (919 MB unpacked) | `SolFileE8Red.bin`, `DictFileRed.bin`: the reduced E8 weight-orbit solution file and its dictionary, read by the E8 scripts of Sections 15 and 18 (`scripts/e8/`, `scripts/e8-iritani/`) |
| `scripts-package-data.tar.xz` | 81 MB (508 MB unpacked) | the `data/` folders of `scripts/e6-iritani/`, `scripts/e7-iritani/`, `scripts/e8-iritani/` and the package files over 5 MB of `scripts/data/`: inputs and stored original outputs of the Iritani packages |
| `scripts-bundles.tar` | 39 MB (39 MB unpacked) | the 17 Stanage job bundles cited in the text (`scripts/*.tar.gz`, already gzipped) and their companion files |
| `cluster.tar.xz` | 221 MB (484 MB unpacked) | `cluster/`: the Stanage copy-backs (job outputs and logs), deduplicated against `scripts/` and against their unpacked twins |
| `work-cited.tar.xz` | 311 MB (402 MB unpacked) | the cited records tarballs of `work/` (d0, d1, s210, s211) and the cited data folders (`work/e6i/data`, `work/eki/data`, `lr8d4`, `lr8d5`, `route2e7/cert7/tracker`, …) |

```bash
cd code
for a in ../*.tar.xz ../*.tar; do tar -xf "$a"; done   # after downloading the assets next to code/
```

The members are the files of the original project with the privacy scrub applied; `../code/SCRUB_RECORD.tsv` lists
every changed file by its path under `code/`, including those that are in the release assets (a changed `.tar.gz`
is listed as one file).
