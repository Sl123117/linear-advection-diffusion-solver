import os
import subprocess

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

SIM_INIT = "simulation.init"
EXECUTABLE = "./advect_diff.ex"
FIGURE_DIR = "figures"

def run_sim(settings_dict):
    """
    Update simulation.init with the given settings, run the solver,
    and return the solver stdout.
    """
    with open(SIM_INIT, 'r') as f:
        lines = f.readlines()

    new_lines = []

    for line in lines:
        stripped = line.strip()
        if stripped.startswith('#') or not stripped:
            new_lines.append(line)
            continue

        parts = stripped.replace('=', ' ').split()
        if not parts:
            new_lines.append(line)
            continue

        key = parts[0]
        if key in settings_dict:
            new_val = settings_dict[key]
            new_lines.append(f"{key} = {new_val}\n")
        else:
            new_lines.append(line)

    with open(SIM_INIT, 'w') as f:
        f.writelines(new_lines)

    if not os.path.exists(EXECUTABLE):
        raise FileNotFoundError(f"{EXECUTABLE} not found. Run 'make' first.")

    result = subprocess.run([EXECUTABLE], capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Simulation failed: {result.stderr}")
    return result.stdout

def main():
    os.makedirs(FIGURE_DIR, exist_ok=True)

    # --- Figures 1 & 2: Diffusion Evolution ---
    print("Generating Figures 1 & 2...")
    for N in [32, 128]:
        # Run 1: Find Steady State time
        settings_1 = {
            'kappa': '1.156', 'ic_type': '3', 'tmax': '10.0',
            'save_snapshots': '.false.', 'N': str(N), 'scheme': '1', 'a': '0.0'
        }
        out1 = run_sim(settings_1)

        # Parse steady state time
        t_steady = 10.0 # Default fallback
        for line in out1.split('\n'):
            if "Steady state reached at time:" in line:
                try:
                    t_val = line.split(":")[-1].strip()
                    t_steady = float(t_val)
                    print(f"  N={N}: Steady state at t={t_steady}")
                except:
                    pass

        # Save snapshots at fixed fractions of the steady-state time.
        settings_2 = settings_1.copy()
        settings_2['tmax'] = str(t_steady)
        settings_2['save_snapshots'] = '.true.'

        run_sim(settings_2)

        # Plot
        fig, axes = plt.subplots(2, 2, figsize=(10, 8))
        fig.suptitle(f"Diffusion Evolution (N={N})")

        # Load snapshots
        # snapshot 0: t=0
        # snapshot 1: t=0.2*T
        # snapshot 2: t=0.5*T
        # snapshot 3: t=0.8*T
        # snapshot 4: t=1.0*T

        snaps = {}
        for i in range(5):
            fname = f"snapshot_{i}.dat"
            if os.path.exists(fname):
                snaps[i] = np.loadtxt(fname)

        # Subplot 1 (Top Left): t=0 & 0.2
        ax = axes[0, 0]
        if 0 in snaps: ax.plot(snaps[0][:,0], snaps[0][:,1], label='t=0.0')
        if 1 in snaps: ax.plot(snaps[1][:,0], snaps[1][:,1], label='t=0.2')
        ax.set_title("t=0 & 0.2")
        ax.legend()
        ax.grid(True)

        # Subplot 2 (Top Right): t=0.5
        ax = axes[0, 1]
        if 2 in snaps: ax.plot(snaps[2][:,0], snaps[2][:,1], label='t=0.5', color='orange')
        ax.set_title("t=0.5")
        ax.grid(True)

        # Subplot 3 (Bot Left): t=0.8
        ax = axes[1, 0]
        if 3 in snaps: ax.plot(snaps[3][:,0], snaps[3][:,1], label='t=0.8', color='green')
        ax.set_title("t=0.8")
        ax.grid(True)

        # Subplot 4 (Bot Right): t=1.0
        ax = axes[1, 1]
        if 4 in snaps: ax.plot(snaps[4][:,0], snaps[4][:,1], label='t=1.0', color='red')
        ax.set_title("t=1.0")
        ax.grid(True)

        plt.tight_layout()
        plt.savefig(os.path.join(FIGURE_DIR, f"Figure_Diffusion_N{N}.png"))
        plt.close()

    # --- Figures 3 & 4: Advection Comparison ---
    print("Generating Figures 3 & 4...")
    for N in [32, 128]:
        fig, axes = plt.subplots(3, 2, figsize=(10, 12))
        fig.suptitle(f"Advection Comparison (N={N})")

        for scheme in [1, 2, 3]:
            for ic in [1, 2]:
                # Row is scheme-1 (0-indexed)
                # Col is ic-1
                row = scheme - 1
                col = ic - 1

                settings = {
                    'kappa': '0.0', 'a': '1.0', 'cfl': '1.0', 'tmax': '2.0',
                    'save_snapshots': '.false.', 'N': str(N),
                    'scheme': str(scheme), 'ic_type': str(ic)
                }
                run_sim(settings)

                try:
                    start_data = np.loadtxt('solution_start.dat')
                    final_data = np.loadtxt('solution_final.dat')

                    ax = axes[row, col]
                    ax.plot(start_data[:,0], start_data[:,1], linestyle='--', label='Initial')
                    ax.plot(final_data[:,0], final_data[:,1], linestyle='-', label='Final')
                    ax.set_title(f"Scheme {scheme}, IC {ic}")
                    if row == 0 and col == 0: ax.legend()
                    ax.grid(True)
                except Exception as e:
                    print(f"Error plotting Scheme {scheme} IC {ic}: {e}")

        plt.tight_layout()
        plt.savefig(os.path.join(FIGURE_DIR, f"Figure_Advection_N{N}.png"))
        plt.close()

    # --- Figure 5: CFL Stability ---
    print("Generating Figure 5...")
    N = 128
    scheme = 3
    fig, axes = plt.subplots(1, 2, figsize=(12, 5))
    fig.suptitle(f"CFL Stability (Lax-Wendroff, N={N})")

    for ic in [1, 2]:
        col = ic - 1
        ax = axes[col]

        # Run A (Stable)
        settings_stable = {
            'kappa': '0.0', 'a': '1.0', 'tmax': '2.0', 'save_snapshots': '.false.',
            'N': str(N), 'scheme': str(scheme), 'ic_type': str(ic), 'cfl': '0.9'
        }
        run_sim(settings_stable)
        try:
            start_data = np.loadtxt('solution_start.dat')
            stable_data = np.loadtxt('solution_final.dat')
        except:
            stable_data = None

        # Run B (Unstable)
        settings_unstable = settings_stable.copy()
        settings_unstable['cfl'] = '1.2'
        run_sim(settings_unstable)
        try:
            unstable_data = np.loadtxt('solution_final.dat')
        except:
            unstable_data = None

        if stable_data is not None:
            ax.plot(start_data[:,0], start_data[:,1], linestyle='--', label='Initial')
            ax.plot(stable_data[:,0], stable_data[:,1], linestyle='-', label='Stable (0.9)')

        if unstable_data is not None:
            ax.plot(unstable_data[:,0], unstable_data[:,1], linestyle=':', label='Unstable (1.2)')

        ax.set_title(f"IC {ic}")
        ax.legend()
        ax.grid(True)
    plt.tight_layout()
    plt.savefig(os.path.join(FIGURE_DIR, "Figure_CFL.png"))
    plt.close()

if __name__ == "__main__":
    main()
