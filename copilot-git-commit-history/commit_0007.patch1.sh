cat > src/viz/viz_pca.py << 'EOF'
import json
import sys
import numpy as np
import matplotlib.pyplot as plt
from sklearn.decomposition import PCA


def load_graph(filename):
    with open(filename, "r", encoding="utf-8") as f:
        return json.load(f)


def seq_to_features(seq):
    """
    Simple feature vector:
    - block length
    - mean value
    - max value
    - min value
    - kappa
    """
    arr = np.array(seq, dtype=float)
    block_len = len(arr)
    mean_val = arr.mean()
    max_val = arr.max()
    min_val = arr.min()
    # kappa = (# composite) / length
    composites = sum(1 for x in arr if x > 2 and any(x % p == 0 for p in range(2, int(x**0.5)+1)))
    kappa = composites / block_len
    return np.array([block_len, mean_val, max_val, min_val, kappa], dtype=float)


def main():
    if len(sys.argv) < 3:
        print("Usage: python -m src.viz.viz_pca input.json output.png")
        return

    infile = sys.argv[1]
    outfile = sys.argv[2]

    data = load_graph(infile)
    nodes = data["nodes"]

    # Build feature matrix
    features = np.array([seq_to_features(n["seq"]) for n in nodes])
    block_lengths = np.array([n["block_len"] for n in nodes])

    # PCA to 2D
    pca = PCA(n_components=2)
    coords = pca.fit_transform(features)

    # Plot
    plt.figure(figsize=(8, 6))
    scatter = plt.scatter(coords[:, 0], coords[:, 1], c=block_lengths, cmap="viridis", s=40)
    plt.colorbar(scatter, label="Block length")
    plt.title("PCA Map of Pmachine Universe")
    plt.xlabel("PC1")
    plt.ylabel("PC2")
    plt.tight_layout()
    plt.savefig(outfile, dpi=200)
    print(f"Wrote PCA plot to {outfile}")


if __name__ == "__main__":
    main()
EOF
