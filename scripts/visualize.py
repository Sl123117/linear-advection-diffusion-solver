import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

# Logic
try:
    # Load data
    start_data = np.loadtxt('solution_start.dat')
    final_data = np.loadtxt('solution_final.dat')

    # Plot
    plt.figure(figsize=(10, 6))
    plt.plot(start_data[:,0], start_data[:,1], label="Initial", linestyle='--', marker='o', markersize=4)
    plt.plot(final_data[:,0], final_data[:,1], label="Final", linestyle='-', marker='x', markersize=4)

    # Styling
    plt.legend()
    plt.title("Advection Result")
    plt.xlabel("x")
    plt.ylabel("u")
    plt.grid(True)

    # Save
    plt.savefig('simulation_plot.png')
    print("Plot saved to simulation_plot.png")

except Exception as e:
    print(f"Error plotting data: {e}")
