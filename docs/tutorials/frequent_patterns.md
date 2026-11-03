# Frequent Subgraph Pattern Mining

fSTG Toolkit integrates {ref}`SPMiner <spminer-ref>` to detect the subgraph patterns that
recur in each spatio-temporal graph of a dataset. This tutorial mines the patterns of the
[example dataset](example_dataset.md), where they reveal the network reorganisations
simulated for each group.

## Prerequisites

1. **Docker** must be installed and running on your machine. See
   [Docker installation docs](https://docs.docker.com/get-docker/).

2. Install the `[frequent]` extra:

   ```shell
   pip install "fSTG-Toolkit[frequent]"
   ```

3. The archive `synthetic_dataset.zip` built in [Building Graphs](building_graphs.md).

## Running Pattern Mining

```shell
python -m fstg_toolkit graph frequent synthetic_dataset.zip
```

On the **first run**, the SPMiner Docker image is built automatically. This may take several
minutes. Subsequent runs use the cached image and are much faster.

The command:
1. Extracts the graphs from the archive into a temporary directory.
2. Starts the SPMiner Docker service.
3. Runs the subgraph mining algorithm on each graph.
4. Saves the detected frequent patterns back into the archive, one file per graph.

SPMiner mines the temporal structure of the graphs (mode `t`): its patterns are made of
networks linked by temporal edges, labelled with their region and their RC5 transitions.
On the example dataset, it finds between 6 and 13 patterns of 4 or 5 networks per subject.

## Viewing the Results

After mining completes, open the dashboard to explore the detected patterns:

```shell
python -m fstg_toolkit dashboard show synthetic_dataset.zip
```

Navigate to the **Frequent Patterns** tab. Patterns found in several subjects are grouped
into unique patterns according to an **equivalence class**:

| Equivalence class | Two patterns are the same when they have the same… |
|-------------------|------------------------------------------------------|
| `structure` | structure |
| `structure-transitions` | structure and transitions |
| `structure-regions-transitions` | structure, regions and transitions |

The figures then show how the unique patterns distribute across subjects, regions and
transitions, for each level of the factors. On the example dataset, the **Temporal dynamics
per region** figure shows that PO transitions only involve the frontoparietal region, and
that the default mode region dominates the dynamics of patients at the pre session.

```{note}
The figures per region show the regions of one instance of each unique pattern. With an
equivalence class that ignores regions, some regions may then be missing: choose
`structure-regions-transitions` to see all of them.
```

## Programmatic Access

The patterns of each graph can be loaded from the archive, keyed by the graph's name and the
mining mode:

```python
from pathlib import Path
from fstg_toolkit.io import DataLoader

patterns = DataLoader(Path('synthetic_dataset.zip')).load_frequent_patterns()

for pattern_id, pattern in patterns[('patient_pre_S04', 't')]:
    print(f"{pattern_id}: {pattern.number_of_nodes()} nodes")
```

The population analysis behind the dashboard figures groups them into unique patterns and
returns its tables as pandas DataFrames:

```python
from fstg_toolkit.frequent import PatternEquivalenceStrategyRegistry
from fstg_toolkit.io import GraphsDataset

dataset = GraphsDataset.from_filepath(Path('synthetic_dataset.zip'))
analysis = dataset.get_frequent_patterns_analysis(
    't', PatternEquivalenceStrategyRegistry.get('structure-regions-transitions'))

# number of transitions per region, transition and factor levels
dynamics = analysis.get_temporal_dynamics(['Factor1', 'Factor2'])
print(dynamics[['Region', 'Transition', 'Factor1', 'Factor2', 'Count']])
```

## Troubleshooting

**Docker not found**
: Ensure Docker is installed and the `docker` CLI is on your `PATH`. Run `docker info` to
  verify the daemon is running. Also, you must be able to run docker in [rootless mode](https://docs.docker.com/engine/security/rootless/).

**First docker image build takes a while**
: The SPMiner image is built from source on first use. This is expected; subsequent calls reuse
  the cached image.

**Mining frequent patterns may take a long time**
: Depending on the size of your graphs and the number of timepoints, mining the frequent may take quite a long time. A progress bar help you to follow the progress.

**No patterns found**
: SPMiner may return empty results if the dataset is small or the graphs are too dissimilar.
  Try increasing the dataset size or adjusting the correlation threshold when building graphs.

## References

- (spminer-ref)=
  Zeghina et al. (2023) *Multi-SPMiner: A Deep Learning Framework for Multi-Graph Frequent Pattern Mining with Application to spatiotemporal Graphs*, Procedia Computer Science, vol. 225, pp. 1094-1103, ISSN 1877-0509, DOI: 10.1016/j.procs.2023.10.097.

## Next Steps

- [Running the Dashboard](running_dashboard.md)
- [API Reference: frequent](../api/frequent.rst)
