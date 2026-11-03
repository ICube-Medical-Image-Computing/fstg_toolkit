# Synthetic example dataset

This directory holds the script that generates the example dataset used throughout the
documentation: 12 simulated subjects (control/patient × pre/post sessions), 18 brain areas in
4 regions, 60 time points each.

```shell
./generate.sh              # writes ./synthetic_dataset/
./generate.sh --no-frequent my_dir   # skips SPMiner (no Docker needed)
```

The script needs fSTG Toolkit installed (the `[frequent]` extra and Docker for the frequent
patterns step). Set `PYTHON` to choose the interpreter, e.g. `PYTHON=python3 ./generate.sh`.

The dataset itself (the scenario, what each step produces and what to expect from the
analysis) is described in the documentation, on the
[Example Dataset](../../docs/tutorials/example_dataset.md) page.
