# Drafting notes

`../main.tex` (with `../sections/`) is the long version of the work, and `../main_summary.tex` (with `../summary/`)
the abridged one. They were written as `main_E_backup.tex` and `main.tex` respectively; the source comments, the
scripts' READMEs and the records in `../code/` use those names ("the long version", `main_E_backup.tex`; "the short
version", `main.tex`). The two files were split at `\section` into `sections/` and `summary/` with no change to the
text, except:

- the title block: credited to the GENUS collaboration (`genus.sty`), without authors, affiliations or e-mail
  addresses;
- `genus.sty` in place of the original page geometry (kept at 0.9 in margins, now on A4 paper) and of the
  `hyperref` call (its options kept through `\hypersetup`); the running head and the workshop disclaimer;
- a claim-status tag (`\genusstatus`) on every theorem, proposition, lemma and corollary;
- one sentence on the Lean formalisation in `rmk:hgstatus` (`sections/s19_higher_genus.tex`) and in Section 10 of
  the summary;
- in the summary, "carried out elsewhere" now points to the long version of this work.

The drafting notes of the original folder (the splice and build scripts behind the "Spliced into main.tex" comments)
are not included.
