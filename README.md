# Linear Advection-Diffusion Solver

Finite-difference solver for the one-dimensional linear advection-diffusion equation,

```text
u_t + a u_x = kappa u_xx
```

The repository includes Fortran simulation code, Python plotting utilities, generated figures, and a technical write-up:
[Numerical_Solution_of_the_Linear_Advection__Diffusion_Equation.pdf](docs/Numerical_Solution_of_the_Linear_Advection__Diffusion_Equation.pdf).

## Features

- Explicit finite-difference time integration on a one-dimensional grid.
- Advection schemes: upwind, centered difference, and Lax-Wendroff.
- Diffusion solve with fixed boundary values.
- Configurable grid size, CFL number, end time, initial condition, and scheme through `simulation.init`.
- Optional solution snapshots for figure generation.
- Python scripts for plotting a single run and regenerating the included figures.

## Repository Layout

| Path | Purpose |
| --- | --- |
| `src/` | Fortran solver source code. |
| `src/advect_diff.f90` | Main simulation driver. |
| `src/problemSetup.f90` | Reads parameters, builds the grid, sets initial conditions, and computes `dt`. |
| `src/finiteDifference.f90` | Advection and diffusion update routines. |
| `src/computeError.f90` | L1 convergence check for diffusion. |
| `src/output.f90` | Writes solution data files. |
| `scripts/` | Python plotting and figure-generation scripts. |
| `simulation.init` | Runtime configuration file. |
| `scripts/visualize.py` | Plots `solution_start.dat` and `solution_final.dat`. |
| `scripts/generate_report.py` | Re-runs parameter sweeps and regenerates the included figure PNGs. |
| `figures/` | Generated result figures and sample plots. |
| `docs/` | Project report. |

## Requirements

- `gfortran`
- `make`
- Python 3 with the packages in `requirements.txt`

Python dependencies can be installed with:

```bash
python3 -m pip install -r requirements.txt
```

## Quick Start

Build the solver:

```bash
make
```

Run the simulation using `simulation.init`:

```bash
make run
```

Create a quick comparison plot from the latest run:

```bash
make plot
```

This writes:

- `solution_start.dat`
- `solution_final.dat`
- `simulation_plot.png`

These runtime outputs are intentionally ignored by git.

## Configuration

Edit `simulation.init` before running:

| Key | Meaning |
| --- | --- |
| `cfl` | CFL factor used to compute the timestep. |
| `kappa` | Diffusion coefficient. Use `0.0` for pure advection. |
| `tmax` | Final simulation time. |
| `N` | Number of physical grid cells. |
| `a` | Advection speed. |
| `ic_type` | `1` sine wave, `2` square wave, `3` diffusion test state. |
| `scheme` | `1` upwind, `2` centered, `3` Lax-Wendroff. |
| `save_snapshots` | `.true.` writes `snapshot_*.dat`; `.false.` disables snapshots. |

For diffusion runs, set `kappa > 0.0` and `ic_type = 3`. For advection runs, set `kappa = 0.0` and choose one of the three advection schemes.

## Regenerating Figures

After building the Fortran executable, run:

```bash
make figures
```

`generate_report.py` updates `simulation.init` repeatedly while running the sweep, so check or reset `simulation.init` afterward if you need a specific default configuration.

## Cleaning Build Artifacts

```bash
make clean
```

This removes the Fortran executable, object files, and module files. Generated `.dat` outputs and quick plots are ignored by git.

## License

No license has been specified yet. Add one before publishing if you want to define reuse permissions.
