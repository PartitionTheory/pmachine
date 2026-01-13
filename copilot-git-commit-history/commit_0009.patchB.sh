#explorer_visual.py
import sys
import math
import numpy as np
import matplotlib
matplotlib.use("Agg")  # Always safe for PNG output
import matplotlib.pyplot as plt
from sklearn.decomposition import PCA

from .explorer_combinatorics import build_combinatorial_universe
from .explorer_features import sequence_to_feature_vector


# ============================================================
# 0009-B: Safety limit (Explorer used 250000)
# ============================================================

MAX_SEQUENCES = 250000   # default safety cap


# ============================================================
# Orientation Normalization (Explorer-style)
# ============================================================

def normalize_orientation(coords, sequences):
    """
    Rotate PCA output so the 'most symmetric' sequence lies on +Y.
    This reproduces Explorer's canonical orientation.
    """

    # Identify the anchor sequence: the one with minimal variance in its blocks
    # (e.g., 3-3-3 for 27, 2-2-2-2-3 for 48, etc.)
    def symmetry_score(seq):
        arr = np.array(seq)
        return np.var(arr)

    anchor_index = min(range(len(sequences)), key=lambda i: symmetry_score(sequences[i]))
    anchor_point = coords[anchor_index]

    # Compute angle of anchor relative to +Y axis
    ax, ay = anchor_point
    angle = math.atan2(ax, ay)   # rotate so anchor lies on +Y

    # Apply rotation
    rot = np.array([
        [ math.cos(-angle), -math.sin(-angle) ],
        [ math.sin(-angle),  math.cos(-angle) ]
    ])

    rotated = coords @ rot.T

    # Optional: snap to nearest 60° for Explorer-like symmetry
    # (comment out if you prefer raw alignment)
    def snap60(theta):
        return round(theta / (math.pi/3)) * (math.pi/3)

    # Compute new anchor angle
    ax2, ay2 = rotated[anchor_index]
    theta2 = math.atan2(ax2, ay2)
    snap = snap60(theta2)

    # Apply snap rotation
    rot2 = np.array([
        [ math.cos(-snap), -math.sin(-snap) ],
        [ math.sin(-snap),  math.cos(-snap) ]
    ])

    return rotated @ rot2.T


# ============================================================
# Main visualization function
# ============================================================

def visualize_universe(N, max_sequences=None):
    global MAX_SEQUENCES

    if max_sequences is not None:
        MAX_SEQUENCES = max_sequences

    # Build universe
    sequences = build_combinatorial_universe(N)

    # Apply safety cap
    if len(sequences) > MAX_SEQUENCES:
        sequences = sequences[:MAX_SEQUENCES]

    # Convert to feature vectors
    features = np.array([sequence_to_feature_vector(seq) for seq in sequences])

    # PCA → 2D
    pca = PCA(n_components=2)
    coords = pca.fit_transform(features)

    # Orientation normalization (Explorer-style)
    coords = normalize_orientation(coords, sequences)

    # Plot
    plt.figure(figsize=(8, 8))
    plt.scatter(coords[:, 0], coords[:, 1], s=10, alpha=0.7)

    # Save PNG
    outname = f"explorer_{N}.png"
    plt.savefig(outname, dpi=200)
    print(f"Saved {outname}")


# ============================================================
# CLI entry point
# ============================================================

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python -m src.viz.explorer_visual <N> [max_sequences]")
        sys.exit(1)

    N = int(sys.argv[1])
    max_seq = int(sys.argv[2]) if len(sys.argv) >= 3 else None

    visualize_universe(N, max_seq)

############ src/viz/explorer_features.py
import numpy as np

def sequence_to_feature_vector(seq):
    """
    Convert a block-sequence (e.g., [3,3,5]) into a fixed-length feature vector.
    This is the 0009-A feature mapping used for PCA visualization.
    """

    # Basic statistics
    length = len(seq)
    total = sum(seq)
    mean = np.mean(seq)
    variance = np.var(seq)
    minimum = min(seq)
    maximum = max(seq)

    # Histogram of block sizes (1..10)
    hist = np.zeros(10)
    for x in seq:
        if 1 <= x <= 10:
            hist[x-1] += 1

    # Normalized histogram
    if length > 0:
        hist_norm = hist / length
    else:
        hist_norm = hist

    # Prime signature (primes up to 29)
    primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]
    prime_counts = np.zeros(len(primes))
    for x in seq:
        for i, p in enumerate(primes):
            if x == p:
                prime_counts[i] += 1

    # Combine all features
    return np.concatenate([
        np.array([length, total, mean, variance, minimum, maximum]),
        hist_norm,
        prime_counts
    ])
