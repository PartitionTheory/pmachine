# pmachine Architecture

The pmachine is organised into three conceptual layers:

## 1. Computation Layer
Responsible for:
- CanonicalTree generation
- kappa computation
- prime/composite analysis
- graph construction

Initially implemented in Python, with a Rust engine planned for acceleration.

## 2. Visualisation Layer
Responsible for:
- PyVis HTML graph generation
- PyQt WebEngine rendering
- colour schemes
- node inspection

## 3. Interface Layer
Responsible for:
- GUI (PyQt)
- CLI (future)
- Rust bindings (future)

The architecture is designed so that the computation engine can be swapped
between Python and Rust without modifying the GUI.
