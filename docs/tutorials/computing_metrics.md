# Computing Graph Metrics

Once the spatio-temporal graphs are built, a set of spatial and temporal metrics
characterises their connectivity and its evolution. This tutorial computes them on the
[example dataset](example_dataset.md).

## Prerequisites

The archive `synthetic_dataset.zip` built in [Building Graphs](building_graphs.md).

## Running the Metrics Command

```shell
python -m fstg_toolkit graph metrics synthetic_dataset.zip
```

The command reads all graphs from the archive, computes the metrics in parallel, and writes
the results back into the same archive. No separate output file is created.

```text
Local metrics calculated on 720 spatial graphs.
Global metrics calculated on 12 ST graphs.
Metrics saved to 'synthetic_dataset.zip'.
```

The 720 spatial graphs are the 60 time points of the 12 subjects.

### Parallel computation

By default, the command uses all available CPU cores minus one. You can limit this:

```shell
python -m fstg_toolkit graph metrics --max-cpus 4 synthetic_dataset.zip
```

## Available Metrics

### Local Metrics (per time point)

Local metrics are computed on the spatial graph of each time point, whose nodes are the
networks of areas at that time point:

| Metric | Description |
|--------|-------------|
| Average degree | Mean of the degree histogram of the networks |
| Assortativity | Degree assortativity coefficient (undefined when all networks have the same degree) |
| Clustering coefficient | Average clustering of the networks |
| Global efficiency | Average inverse shortest path length between networks |
| Density | Ratio of existing spatial edges to possible ones |
| Modularity | Modularity of the communities found by greedy modularity maximisation |

### Global Metrics (per spatio-temporal graph)

Global metrics are computed on the temporal edges of each spatio-temporal graph. A
reorganisation event is a temporal edge with another transition than EQ.

| Metric | Description |
|--------|-------------|
| Transitions distribution | Number of temporal edges of each RC5 transition (EQ, PP, PPi, PO) |
| Reorganisation rate | Fraction of temporal edges that are reorganisation events |
| Burstiness | Burstiness of the times between reorganisation events (−1: regular, 0: random, 1: bursty) |
| Memory | Correlation between consecutive times between reorganisation events |

## Accessing Metrics Programmatically

After running the command, the metrics are stored in the archive as two tables, indexed by
the factors and the subject (and the time point for local metrics):

```python
from pathlib import Path
from fstg_toolkit.io import DataLoader

metrics = DataLoader(Path('synthetic_dataset.zip')).load_metrics()
local_metrics = metrics['local']    # one row per subject and time point
global_metrics = metrics['global']  # one row per subject

print(global_metrics.groupby(level=['Factor1', 'Factor2']).mean().round(3))
```

On the example dataset, the averages per group show the differences built into the
scenario: patients at the pre session have the most PP and PPi transitions, no PO
transition, and the highest reorganisation rate.

```text
                Reorganisation rate Burstiness Memory Transitions distribution
                                                                            EQ      PP     PPi     PO
Factor1 Factor2
control post                  0.047      0.056 -0.977                  286.333   5.333   5.333  3.333
        pre                   0.055      0.046 -0.994                  284.333   6.000   6.000  4.667
patient post                  0.051      0.007 -0.974                  286.333   6.667   6.667  2.000
        pre                   0.066      0.030 -0.700                  285.000  10.000  10.000  0.000
```

As the matrices are simulated with random noise, your numbers may differ slightly.

## Next Steps

- [Frequent Pattern Mining](frequent_patterns.md)
- [Running the Dashboard](running_dashboard.md)
- [API Reference: metrics](../api/metrics.rst)
