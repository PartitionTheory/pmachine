# pmachine

The pmachine (Partition Theory Machine) is a computational and visual exploration engine
for a structured universe of integer sequences generated through canonical factor‑arrangement rules.

This repository contains:

- the Python exploration layer (GUI and visualisation)
- the mathematical CanonicalTree engine
- the Rust engine scaffold for future acceleration
- documentation of the underlying theory

The pmachine is designed to evolve as the theory evolves.

## Structure


## Status

This is the genesis commit.

## CLI Explorer

A simple command-line explorer is available:

```bash
python -m src.cli

Examples
pmachine> seed 2 2 3 2
pmachine> universe
pmachine> neighbors 4 6
pmachine> orbit 4 6 6
pmachine> ttp 4 6
pmachine> info 2 2 3 2


---

### 3. Record Commit 0004

Then:

```bash
git status
git add src/cli.py README.md
git commit -m "Commit 0004 — pmachine CLI explorer for universe and dynamics"
