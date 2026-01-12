import json
import sys
import numpy as np
import matplotlib.pyplot as plt
from sklearn.decomposition import PCA
from sklearn.preprocessing import StandardScaler
from math import log2


def load_graph(filename):
    with open(filename, "r", encoding="utf-8") as f:
        return json.load(f)


# -----------------------------
# Helper functions
# -----------------------------
def entropy(counts):
    total = sum(counts)
    if total == 0:
        return 0.0
    probs = [c / total for c in counts if c > 0]
    return -sum(p * log2(p) for p in probs)


def prime_factors(n):
    factors = []
    d = 2
    while d * d <= n:
        while n % d == 0:
            factors.append(d)
            n //= d
        d += 1
    if n > 1:
        factors.append(n)
    return factors


def is_terminal_composite_pair(seq):
    """
    Explorer-style reduction rule:
    Remove 2-term sequences where both terms are composite.
    """
    if len(seq) != 2:
        return False
    a, b = seq
    return (a > 1 and b > 1 and
            any(a % p == 0 for p in range(2, int(a**0.5)+1)) and
            any(b % p == 0 for p in range(2, int(b**0.5)+1)))


def seq_to_features(node):
    seq = node["seq"]
    arr = np.array(seq, dtype=float)

    # 1. Block structure
    block_len = len(arr)
    mean_val = arr.mean()
    var_val = arr.var()

    # 2. Prime structure
    all_primes = []
    for x in seq:
        all_primes.extend(p for p in prime_factors(x) if p > 1)

    prime_count = len(all_primes)
    largest_prime = max(all_primes) if all_primes else 0
    prime_hist = [all_primes.count(p) for p in [2, 3, 5, 7, 11, 13]]
    prime_entropy = entropy(prime_hist)

    # 3. Composite structure
    composites = [x for x in seq if x > 1 and any(x % p == 0 for p in range(2, int(x**0.5)+1))]
    composite_count = len(composites)
    max_composite = max(composites) if composites else 0
    composite_hist = [composites.count(x) for x in set(composites)]
    composite_entropy = entropy(composite_hist)

    # 4. Factor distribution
    all_factors = []
    for x in seq:
        all_factors.extend(prime_factors(x))

    factor_hist = [all_factors.count(p) for p in [2, 3, 5, 7, 11, 13]]
    factor_entropy = entropy(factor_hist)

    # 5. Dynamic metrics
    kappa = node["kappa"]
    degree = node.get("degree", 0)

    # 6. Signature metrics
    if all_primes:
        sig_entropy = entropy(prime_hist)
        sig_spread = max(all_primes) - min(all_primes)
    else:
        sig_entropy = 0.0
        sig_spread = 0.0

    return np.array([
        block_len, mean_val, var_val,
        prime_count, largest_prime, prime_entropy,
        composite_count, max_composite, composite_entropy,
        *factor_hist, factor_entropy,
        degree, kappa,
        sig_entropy, sig_spread
    ], dtype=float)


# -----------------------------
# Main
# -----------------------------
def main():
    if len(sys.argv) < 3:
        print("Usage: python -m src.viz.viz_pca input.json output.png [--reduced]")
        return

    infile = sys.argv[1]
    outfile = sys.argv[2]
    reduced_mode = ("--reduced" in sys.argv)

    data = load_graph(infile)
    nodes = data["nodes"]

    # Precompute degrees
    id_to_degree = {n["id"]: 0 for n in nodes}
    for e in data["edges"]:
        id_to_degree[e["source"]] += 1
        id_to_degree[e["target"]] += 1
    for n in nodes:
        n["degree"] = id_to_degree[n["id"]]

    # Explorer-style reduction
    if reduced_mode:
        nodes = [n for n in nodes if not is_terminal_composite_pair(n["seq"])]
        print(f"Explorer-style reduction applied: {len(nodes)} nodes remain.")

    # Build feature matrix
    features = np.array([seq_to_features(n) for n in nodes])

    # Normalize
    scaler = StandardScaler()
    features_norm = scaler.fit_transform(features)

    # PCA
    pca = PCA(n_components=2)
    coords = pca.fit_transform(features_norm)

    print("Explained variance ratio:", pca.explained_variance_ratio_)

    # Colour by block length
    block_lengths = np.array([n["block_len"] for n in nodes])

    plt.figure(figsize=(8, 6))
    scatter = plt.scatter(coords[:, 0], coords[:, 1], c=block_lengths, cmap="viridis", s=40)
    plt.colorbar(scatter, label="Block length")
    plt.title("PCA Map (Raw)" if not reduced_mode else "PCA Map (Explorer-Reduced)")
    plt.xlabel("PC1")
    plt.ylabel("PC2")
    plt.tight_layout()
    plt.savefig(outfile, dpi=200)
    print(f"Wrote PCA plot to {outfile}")


if __name__ == "__main__":
    main()
