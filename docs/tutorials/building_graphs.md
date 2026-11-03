# Building Spatio-Temporal Graphs

This tutorial builds the spatio-temporal graphs of the [example dataset](example_dataset.md)
from its inputs: the description of the brain areas and the correlation matrices of each
subject.

## Prerequisites

- fSTG Toolkit installed (`pip install fSTG-Toolkit`)
- The inputs of the example dataset: generate them with
  `examples/synthetic_dataset/generate.sh --no-frequent` (see
  [Example Dataset](example_dataset.md)), then go to the `synthetic_dataset/` directory.

With your own data, replace these files by your areas description and your matrices files.

## 1. The Areas Description

The areas are described in a CSV file with the columns `Id_Area`, `Name_Area` and
`Name_Region`. The example dataset has 18 areas in 4 regions (`areas.csv`):

```text
Id_Area,Name_Area,Name_Region
1,VIS_1,Visual
2,VIS_2,Visual
...
9,DMN_1,Default mode
...
18,FPN_5,Frontoparietal
```

The column names `Name_Area` and `Name_Region` are the defaults; use the `-acn` / `-rcn`
options of `graph build` for other names.

## 2. The Correlation Matrices

Each subject is a sequence of correlation matrices of shape `(T, N, N)`, where `T` is the
number of time points and `N` the number of areas (the number of rows of `areas.csv`).
Sequences are stored in NumPy files: a `.npy` file holds one sequence, named after the
file (extension included), and a `.npz` file holds one or several sequences, named after
their keys.

In the example dataset, each subject is in its own file, `matrices/<subject>.npz`, with a
single key named after the subject:

```python
import numpy as np

matrices = np.load('matrices/patient_pre_S04.npz')
print(list(matrices.keys()))             # ['patient_pre_S04']
print(matrices['patient_pre_S04'].shape)  # (60, 18, 18)
```

The name of a sequence becomes the name of its graph. Names made of parts separated by `_`
or `/`, like `patient_pre_S04`, are split into factors (here the group and the session) and
a subject identifier, used by the metrics and the dashboard (see
[Factor and Subject Detection](../usage.md#factor-and-subject-detection)).

## 3. Build the Graphs

Run the `build` command with the areas description and all the matrices files:

```shell
python -m fstg_toolkit graph build -t 0.4 -o synthetic_dataset areas.csv matrices/*.npz
```

A progress bar shows the graphs being built, one per sequence. On completion,
`synthetic_dataset.zip` is created (the `.zip` extension is added when missing).

If two sequences have the same name, the last one replaces the first one, and a warning is
printed.

### Common options

| Flag | Default | Description |
|------|---------|-------------|
| `-o` | `output.zip` | Output archive path |
| `-t` | `0.4` | Correlation threshold |
| `--absolute-thresholding` | on | Threshold on absolute correlation values |
| `--no-raw` | off | Exclude raw matrices from the archive |
| `--max-cpus` | all-1 | Maximum number of parallel workers |

### Interactive selection

Use `--select` to choose a single sequence to build among those of the files:

```shell
python -m fstg_toolkit graph build --select -o patient_pre_S04 areas.csv matrices/*.npz
```

## 4. Inspect the Output

The output archive contains:

- one JSON file per spatio-temporal graph (`patient_pre_S04.json`, …);
- `areas.csv`, the areas description;
- one raw matrices file per graph (`patient_pre_S04.npy`, …), unless `--no-raw` was passed.

The archive can be loaded as a dataset, which lists the subjects with their factors:

```python
from pathlib import Path
from fstg_toolkit.io import GraphsDataset

dataset = GraphsDataset.from_filepath(Path('synthetic_dataset.zip'))
print(dataset.subjects)
#                                          Graph               Matrix
# Factor1 Factor2 Subject
# patient pre     S04       patient_pre_S04.json  patient_pre_S04.npy
#         post    S06      patient_post_S06.json patient_post_S06.npy
# ...

graph = dataset.get_graph(('patient', 'pre', 'S04'))
print(f"Nodes: {graph.number_of_nodes()}, Edges: {graph.number_of_edges()}")
```

Each node of a graph is a network of areas at a time point; spatial edges link the
correlated networks of a time point, and temporal edges link networks of consecutive time
points with their RC5 transition (see [Spatio-Temporal Graphs](../concepts/spatio_temporal_graphs.md)).

## Next Steps

- [Computing Metrics](computing_metrics.md)
- [Running the Dashboard](running_dashboard.md)
