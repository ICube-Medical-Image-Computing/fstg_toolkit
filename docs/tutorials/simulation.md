# Simulating Graphs and Matrices

fSTG Toolkit provides simulators for generating synthetic data, useful for testing,
benchmarking, and validating analysis pipelines. A simulation goes through three steps:

1. **patterns** — small spatio-temporal graphs describing a connectivity change;
2. **sequences** — spatio-temporal graphs chaining patterns and steady states;
3. **correlations** — correlation matrices consistent with a spatio-temporal graph, from
   which graphs can be built back as from real data.

The [example dataset](example_dataset.md) is generated with these steps; this tutorial uses
its patterns as examples. The commands are run from the `synthetic_dataset/` directory.

## Generating Patterns

### Via the CLI

The `graph simulate pattern` command describes a pattern with three strings:

1. the **networks** at each time instant, separated by `/`: each network is written
   `first:last,region,strength`, for the areas `first` to `last` in region `region`, with
   an internal correlation `strength`;
2. the **spatial edges** between networks, written `source,target,correlation`;
3. the **temporal edges** between networks of consecutive instants, written
   `source,target`; a range `first-last` on one side writes a split (`3,8-9`) or a merge
   (`8-9,14`).

Networks are numbered from 1, in the order of the description and across time instants.

The resting state of the example dataset is a single instant with 5 networks, two of them
being anti-correlated:

```shell
python -m fstg_toolkit graph simulate -o patterns/baseline pattern \
  "1:4,1,0.7 5:8,2,0.7 9:13,3,0.75 14:16,4,0.65 17:18,4,0.65" "1,2,0.6 3,4,-0.55"
```

The default mode split is a 3-instant pattern: the default mode network (network 3, areas
9–13) splits into networks 8 and 9 at the second instant, which merge back into network 14
at the third one:

```shell
B="1:4,1,0.7 5:8,2,0.7 9:13,3,0.75 14:16,4,0.65 17:18,4,0.65"
python -m fstg_toolkit graph simulate -o patterns/dmn_split pattern \
  "$B/1:4,1,0.7 5:8,2,0.7 9:10,3,0.8 11:13,3,0.8 14:16,4,0.65 17:18,4,0.65/$B" \
  "1,2,0.6 3,4,-0.55 6,7,0.6 8,10,-0.55 12,13,0.6 14,15,-0.55" \
  "1,6 2,7 3,8-9 4,10 5,11 6,12 7,13 8-9,14 10,15 11,16"
```

The pattern is written to an archive (default: `output.zip`); the `.zip` extension is
added to the `-o` path if missing.

The temporal edges are only a guide: when graphs are built from the simulated matrices,
transitions are computed from the areas of the networks. Transitions that cannot be
written in the description, such as PO, then appear on their own, as in the
frontoparietal reconfiguration of the example dataset.

### Via the API

The `generate_pattern` function takes the same description as Python lists: area ranges,
region and strength of each network per instant, spatial edges, and temporal edges with
their kind (`'eq'`, `'split'`, `'merge'`, or any other string for PO):

```python
from fstg_toolkit import generate_pattern

baseline = generate_pattern(
    networks_list=[[((1, 4), 1, 0.7), ((5, 8), 2, 0.7), ((9, 13), 3, 0.75),
                    ((14, 16), 4, 0.65), ((17, 18), 4, 0.65)]],
    spatial_edges=[(1, 2, 0.6), (3, 4, -0.55)],
    temporal_edges=[])
```

## Generating Sequences

### Via the CLI

The `graph simulate sequence` command chains patterns: `p1`, `p2`, … refer to the pattern
files in the order they are given, and an integer repeats the last instant of the preceding
pattern as steady states. The sequence must start with a pattern.

```shell
# resting state, 5 steady states, default mode split, 4 steady states, ...
python -m fstg_toolkit graph simulate -o sequences/patient_pre_S04 sequence \
  patterns/baseline.zip patterns/dmn_split.zip patterns/fpn_reconf.zip patterns/vis_dmn_coupling.zip \
  "p1 5 p2 4 p2 6 p4 5 p2 4 p2 5 p4 6 p2 3"
```

### Via the API

`SpatioTemporalGraphSimulator` takes the patterns as named arguments, and `simulate` the
sequence as separate arguments:

```python
from fstg_toolkit import SpatioTemporalGraphSimulator, load_spatio_temporal_graph

simulator = SpatioTemporalGraphSimulator(
    p1=load_spatio_temporal_graph('patterns/baseline.zip'),
    p2=load_spatio_temporal_graph('patterns/dmn_split.zip'))

# resting state, 5 steady states, default mode split, 3 steady states
graph = simulator.simulate('p1', 5, 'p2', 3)
```

## Simulating Correlation Matrices

### Via the CLI

```shell
python -m fstg_toolkit graph simulate -o matrices/patient_pre_S04 correlations -t 0.4 sequences/patient_pre_S04.zip
```

The matrices are written to `matrices/patient_pre_S04.npz`, under the name
`patient_pre_S04`: this is the name that `graph build` gives to the graph built from them.
Simulating each subject into its own file therefore yields one graph per subject:

```shell
python -m fstg_toolkit graph build -o synthetic_dataset areas.csv matrices/*.npz
```

### Via the API

`CorrelationMatrixSequenceSimulator` generates a correlation matrix sequence consistent
with the connectivity of a spatio-temporal graph:

```python
import numpy as np
from fstg_toolkit import CorrelationMatrixSequenceSimulator, load_spatio_temporal_graph

graph = load_spatio_temporal_graph('sequences/patient_pre_S04.zip')
matrices = CorrelationMatrixSequenceSimulator(graph, threshold=0.4).simulate()
print(matrices.shape)  # (60, 18, 18)

np.savez_compressed('patient_pre_S04.npz', patient_pre_S04=matrices)
```

## Next Steps

- [Example Dataset](example_dataset.md)
- [Building Graphs](building_graphs.md)
- [API Reference: simulation](../api/simulation.rst)
