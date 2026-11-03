# Simulating Graphs and Matrices

fSTG Toolkit provides two simulators for generating synthetic data, useful for testing,
benchmarking, and validating analysis pipelines.

## CorrelationMatrixSequenceSimulator

Given an existing spatio-temporal graph, this simulator regenerates the underlying correlation
matrix sequence that is consistent with the graph's connectivity structure.

```python
from fstg_toolkit import load_spatio_temporal_graph, CorrelationMatrixSequenceSimulator
import numpy as np

# Load an existing graph
graph = load_spatio_temporal_graph('my_graphs.zip', 'subject1')

# Create the simulator
simulator = CorrelationMatrixSequenceSimulator(graph, threshold=0.4)

# Simulate
matrices = simulator.simulate()  # shape: (T, N, N)
print(f"Simulated {matrices.shape[0]} correlation matrices of size {matrices.shape[1]}x{matrices.shape[2]}")

# Save for reuse
np.savez_compressed('simulated.npz', simulated=matrices)
```

### Via the CLI

```shell
python -m fstg_toolkit graph simulate -o control_S01 correlations my_graph.zip -t 0.4
```

The matrices are written to `control_S01.npz`, under the name `control_S01`: this is the
name that `graph build` gives to the graph built from them. Simulating each subject into its
own file therefore yields one graph per subject:

```shell
python -m fstg_toolkit graph build -o my_dataset.zip areas.csv control_S01.npz patient_S02.npz
```

## SpatioTemporalGraphSimulator

Generates a full spatio-temporal graph from a sequence of pattern graphs. Useful for constructing
controlled synthetic datasets with known connectivity transitions.

```python
from fstg_toolkit import SpatioTemporalGraphSimulator, load_spatio_temporal_graph

# Load pattern graphs
pattern1 = load_spatio_temporal_graph('pattern1.zip')
pattern2 = load_spatio_temporal_graph('pattern2.zip')

# Assemble a simulator with named patterns
simulator = SpatioTemporalGraphSimulator(p1=pattern1, p2=pattern2)

# Simulate: 3 steady states, then pattern p1, then 2 steady states, then pattern p2
graph = simulator.simulate(3, 'p1', 2, 'p2')
```

## Generating Pattern Graphs

The `generate_pattern` function creates a single-step spatio-temporal graph pattern from a
programmatic description:

```python
from fstg_toolkit import generate_pattern

# One network: areas 1 to 3, region 0, internal strength 0.8
networks = [[(  (1, 3), 0, 0.8  )]]

pattern = generate_pattern(networks_list=networks)
```

### Via the CLI

The `graph simulate pattern` command accepts the same description in a compact string format:

```shell
# One network (areas 1–3, region 0, strength 0.8)
python -m fstg_toolkit graph simulate pattern "1:3,0,0.8"

# Two networks over two time steps, with spatial and temporal edges
python -m fstg_toolkit graph simulate pattern "1:3,1,0.8 4:6,2,0.7/1:3,1,0.8 4:6,2,0.7" "1,2,0.6 3,4,0.6" "1,3 2,4"
```

Networks are numbered from 1, in the order of the description and across time instants:
here, networks 1 and 2 are at the first instant and networks 3 and 4 at the second one.

The CLI command writes the generated graph to an archive (default: `output.zip`). Use `-o` to
set a custom output path; the `.zip` extension is added if missing:

```shell
python -m fstg_toolkit graph simulate -o my_pattern pattern "1:3,0,0.8"  # writes my_pattern.zip
```

### Generating a Sequence via the CLI

```shell
# Simulate a graph from two patterns: p1 and p2 refer to the pattern files in the order
# they are given; the sequence is: pattern1, 5 steady states, pattern2, 3 steady states
python -m fstg_toolkit graph simulate -o my_sequence sequence pattern1.zip pattern2.zip "p1 5 p2 3"
```

The sequence must start with a pattern: steady states repeat the last instant of the
preceding pattern.

## Next Steps

- [Building Graphs](building_graphs.md)
- [API Reference: simulation](../api/simulation.rst)
