# AI transcripts

Where an AI system produced a substantial calculation, argument or proof
strategy, commit the transcript or reasoning trace here, where the tool's terms
permit. Name files `YYYY-MM-DD-<tool>-<topic>.md`.

## This project

The work was done in Claude Code sessions (September–November 2026). The raw session logs, the session notes and
the orchestration records of the multi-agent workflows (journals and workflow scripts) are not included: they are
very large, mix this project with others, and contain local machine paths. The record of what the AI agents
produced is kept in the project, next to the material it concerns:

| What | Where (under `../code/`) |
|---|---|
| Reports of the proof and verification workflows (author, verifier, attacker and referee passes) for the Iritani sections | the `REPORT.txt` files under `work/route2e7/` and `work/route2e8/`, and those packaged in `scripts/e6-iritani/`, `scripts/e7-iritani/`, `scripts/e8-iritani/` (with their `README.txt`) |
| Proof notes of the E7 and E8 sheet arguments | `work/route2e7/rE7/notes/R-E7-proof.txt`, `work/route2e8/o2/notes/R-E8-proof.txt`, `work/route2e8/d0/LEMMA-A-E8.txt` |
| The higher-genus checks and their records | `work/hg/`, `scripts/hg/` |
| The calibration at the orbifold point: the reverification, the final record and the citation check | `work/m1/r3/logs/`, `work/m1/final/`, `work/m1/cite/CITATIONS.txt` |
| The Lean formalisation: stages, decisions and the verifier and attacker reviews | `lean/README.md` |
| Every verification run, with its verdict | `scripts/logs/`, `scripts/logs/SUMMARY.tsv`, `scripts/README.md` |
