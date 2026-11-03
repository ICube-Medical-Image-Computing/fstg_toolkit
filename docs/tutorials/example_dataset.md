(example-dataset)=
# Example Dataset

The tutorials share a single synthetic dataset, so that their commands can be chained from
the raw inputs to the frequent patterns. It is generated with the simulation commands of fSTG
Toolkit, from a scenario designed so that every step of the analysis has something to show.

The generation script is versioned in the repository, under
[`examples/synthetic_dataset/`](https://github.com/ICube-Medical-Image-Computing/fstg_toolkit/tree/main/examples/synthetic_dataset).

## Scenario

The dataset mimics a small longitudinal study: a **control** and a **patient** group, each
scanned at two sessions (**pre** and **post**), with 3 subjects per group, which makes
12 spatio-temporal graphs of 60 time points.

The brain is reduced to 18 areas in 4 regions, described in `areas.csv`:

| Region         | Areas   | Networks at rest                          |
|----------------|---------|-------------------------------------------|
| Visual         | 1 – 4   | one network                               |
| Somatomotor    | 5 – 8   | one network                               |
| Default mode   | 9 – 13  | one network                               |
| Frontoparietal | 14 – 18 | two sub-networks (areas 14–16 and 17–18)  |

Each subject's time course is a sequence of four connectivity **patterns**, separated by
steady states:

| Pattern | Name               | Instants | What happens                                                                                           | Transitions  |
|---------|--------------------|----------|--------------------------------------------------------------------------------------------------------|--------------|
| `p1`    | `baseline`         | 1        | Resting state.                                                                                         | —            |
| `p2`    | `dmn_split`        | 3        | The default mode network splits into two networks, then merges back.                                   | PPi, PP      |
| `p3`    | `fpn_reconf`       | 3        | The two frontoparietal sub-networks exchange area 16 (14–16 + 17–18 → 14–15 + 16–18), then go back.    | PPi, PO, PP  |
| `p4`    | `vis_dmn_coupling` | 3        | The visual and default mode networks become correlated, without any change of the networks themselves. | —            |

The groups differ by the patterns they go through:

- **controls** mostly reconfigure their frontoparietal network (`p3`), with an occasional
  default mode split (`p2`);
- **patients**, at the pre-session, repeatedly split their default mode network (`p2`) and
  show the visual/default mode coupling (`p4`), but never reconfigure their frontoparietal
  network;
- **patients**, at the post session, get closer to controls: fewer default mode splits and
  some frontoparietal reconfigurations.

Subject names follow the `group_session_subject` convention (e.g. `patient_pre_S04`), so
that the group and the session are detected as factors (see
[Factor and Subject Detection](../usage.md#factor-and-subject-detection)).

## Generating the Dataset

Run the script from any directory; it writes everything into `synthetic_dataset/`:

```shell
examples/synthetic_dataset/generate.sh
```

The last step mines frequent patterns with SPMiner, which needs Docker and the `[frequent]`
extra (see [Frequent Pattern Mining](frequent_patterns.md)). Pass `--no-frequent` to skip it.
The whole generation takes a few minutes, most of it for the first build of the SPMiner
Docker image.

The script runs the following steps, described in detail in the tutorials. In the excerpts
below, `$FSTG` stands for `python -m fstg_toolkit`.

### 1. Simulate the patterns

Each pattern is described with the compact syntax of `graph simulate pattern` (see
[Simulating Graphs and Matrices](simulation.md)): the networks at each instant (areas,
region, internal strength), the spatial edges between networks (with their correlation), and
the temporal edges.

```{literalinclude} ../../examples/synthetic_dataset/generate.sh
:language: shell
:start-after: "# [patterns]"
:end-before: "# [/patterns]"
```

### 2. Simulate the subjects

Each subject chains the patterns into a spatio-temporal graph of 60 instants (`graph simulate
sequence`), from which correlation matrices are simulated (`graph simulate correlations`).
Each matrix file is named after the subject, which gives its name to the graph built from it.

```{literalinclude} ../../examples/synthetic_dataset/generate.sh
:language: shell
:start-after: "# [subjects]"
:end-before: "# [/subjects]"
```

### 3. Build the graphs and compute the metrics

The spatio-temporal graphs are then built back from the simulated matrices, as they would be
from real fMRI data, and their metrics computed (see [Building Graphs](building_graphs.md)
and [Computing Metrics](computing_metrics.md)).

```{literalinclude} ../../examples/synthetic_dataset/generate.sh
:language: shell
:start-after: "# [analysis]"
:end-before: "# [/analysis]"
```

### 4. Mine the frequent patterns

```{literalinclude} ../../examples/synthetic_dataset/generate.sh
:language: shell
:start-after: "# [frequent]"
:end-before: "# [/frequent]"
:dedent: 2
```

## Output Files

```text
synthetic_dataset/
├── areas.csv                  # brain areas and regions
├── patterns/                  # the 4 simulated patterns (baseline.zip, dmn_split.zip, …)
├── sequences/                 # one simulated graph per subject (control_pre_S01.zip, …)
├── matrices/                  # one matrices file per subject (control_pre_S01.npz, …)
└── synthetic_dataset.zip      # the dataset: graphs, matrices, metrics and frequent patterns
```

`synthetic_dataset.zip` is the archive used by the tutorials. `areas.csv` and the files in
`matrices/` are the inputs a real study would start from.

## What to Expect

As the correlation matrices are simulated with random noise, numbers vary slightly from one
generation to another, but the differences between groups are built into the scenario:

- **Transitions.** Patients at the pre-session have the most PP and PPi transitions (about
  10 of each per subject, against about 6 for the other groups) and no PO transition, as
  they never reconfigure their frontoparietal network. Their reorganization rate is the
  highest.
- **Spatial metrics.** Most instants are at rest, with a density of 0.2 and a modularity of
  0.5. The visual/default mode coupling, only found in patients, stands out at the instants
  where it happens: the density rises to 0.3 and the modularity drops to about 0.17. The
  default mode split adds a network, which lowers the density to about 0.13.
- **Frequent patterns.** In patterns, PO transitions only involve the frontoparietal region,
  while PP and PPi transitions involve the default mode and frontoparietal regions. The
  default mode region dominates the temporal dynamics of patients at the pre-session.

## Next Steps

- [Building Graphs](building_graphs.md)
- [Simulating Graphs and Matrices](simulation.md)
