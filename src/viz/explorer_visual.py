import numpy as np
import matplotlib.pyplot as plt
from sklearn.decomposition import PCA

from .explorer_combinatorics import build_combinatorial_universe, prime_factors


def feature_vector(seq):
    """Compute a fixed-length feature vector for any block sequence."""
    k = len(seq)
    logs = np.log(seq)
    pf = [len(prime_factors(b)) for b in seq]

    # A. Length features
    f_len = [
        k,
        1 if k == 2 else 0,
        1 if k == 3 else 0,
        1 if k == 4 else 0,
        1 if k == 5 else 0,
    ]

    # B. Log-scale stats
    f_log = [
        np.mean(logs),
        np.std(logs),
        np.min(logs),
        np.max(logs),
        np.max(logs) - np.min(logs),
    ]

    # C. Prime-factor complexity
    pf_arr = np.array(pf)
    f_pf = [
        np.mean(pf_arr),
        np.max(pf_arr),
        np.sum(pf_arr == 1),
        np.sum(pf_arr == 2),
        np.sum(pf_arr >= 3),
    ]

    # D. Symmetry / shape
    if k > 1:
        palindrome_score = np.sum(np.abs(logs - logs[::-1]))
        variation = np.sum(np.abs(np.diff(logs)))
        end_diff = logs[0] - logs[-1]
    else:
        palindrome_score = 0
        variation = 0
        end_diff = 0

    f_shape = [palindrome_score, variation, end_diff]

    # E. Positional weighting
    if k > 1:
        pos = np.linspace(0, 1, k)
        weighted = pos * logs
        f_pos = [np.mean(weighted), np.var(weighted)]
    else:
        f_pos = [0, 0]

    return np.array(f_len + f_log + f_pf + f_shape + f_pos)


def visualize_universe(N):
    """Compute features, run PCA, and plot the Explorer universe."""
    universe = build_combinatorial_universe(N)

    # Compute feature matrix
    X = np.array([feature_vector(seq) for seq in universe])

    # PCA to 2D
    pca = PCA(n_components=2)
    coords = pca.fit_transform(X)

    # Plot
    plt.figure(figsize=(10, 8))
    for (x, y), seq in zip(coords, universe):
        plt.scatter(x, y, s=60, alpha=0.8)
        plt.text(x, y, str(seq), fontsize=9, ha='center', va='center')

    plt.title(f"Explorer Visual Embedding for N = {N}")
    plt.xlabel("PCA 1")
    plt.ylabel("PCA 2")
    plt.grid(True)
    plt.tight_layout()
    plt.savefig(f"explorer_{N}.png", dpi=200)
    print(f"Saved explorer_{N}.png")



if __name__ == "__main__":
    import sys
    if len(sys.argv) < 2:
        print("Usage: python -m src.viz.explorer_visual N")
        sys.exit(1)

    N = int(sys.argv[1])
    visualize_universe(N)
