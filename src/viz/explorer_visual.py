import sys
import math
import argparse
import numpy as np
import matplotlib
matplotlib.use("Agg")  # Always safe for PNG output
import matplotlib.pyplot as plt
from sklearn.decomposition import PCA

from .explorer_combinatorics import build_combinatorial_universe_from_blocks
from .explorer_features import sequence_to_feature_vector


# ============================================================
# Safety limit (Explorer-V2)
# ============================================================

MAX_SEQUENCES_DEFAULT = 250000


# ============================================================
# Orientation normalization (Explorer-style)
# ============================================================

def find_anchor_index(sequences, blocks):
    """
    Try to find the canonical anchor sequence corresponding to the input blocks.
    We treat sequences as equivalent if they have the same multiset of values.
    """
    target_sorted = sorted(blocks)
    for i, seq in enumerate(sequences):
        if sorted(seq) == target_sorted:
            return i
    return None


def normalize_orientation(coords, sequences, blocks):
    """
    Rotate PCA output so the canonical anchor sequence (usually the input
    block list) lies on +Y. Falls back to a symmetry heuristic if the anchor
    can't be found.
    """
    if len(coords) == 0:
        return coords

    # Prefer explicit anchor: the input blocks
    anchor_index = find_anchor_index(sequences, blocks)

    # Fallback: most symmetric sequence (minimal variance)
    if anchor_index is None:
        def symmetry_score(seq):
            arr = np.array(seq)
            return np.var(arr)
        anchor_index = min(range(len(sequences)),
                           key=lambda i: symmetry_score(sequences[i]))

    anchor_point = coords[anchor_index]
    ax, ay = anchor_point

    # If anchor is at origin (degenerate), skip
    if ax == 0 and ay == 0:
        return coords

    # Compute angle of anchor relative to +Y axis
    angle = math.atan2(ax, ay)  # rotate so anchor lies on +Y

    # First rotation: align anchor with +Y
    rot = np.array([
        [ math.cos(-angle), -math.sin(-angle) ],
        [ math.sin(-angle),  math.cos(-angle) ]
    ])
    rotated = coords @ rot.T

    # Optional: snap to nearest 60° to mimic Explorer's grid symmetry
    def snap60(theta):
        return round(theta / (math.pi/3)) * (math.pi/3)

    ax2, ay2 = rotated[anchor_index]
    theta2 = math.atan2(ax2, ay2)
    snap = snap60(theta2)

    rot2 = np.array([
        [ math.cos(-snap), -math.sin(-snap) ],
        [ math.sin(-snap),  math.cos(-snap) ]
    ])

    return rotated @ rot2.T


# ============================================================
# Main visualization function
# ============================================================

def visualize_blocks(blocks, max_sequences=None):
    """
    Explorer-V2 visualizer.

    - blocks: list of integers, e.g. [4,6,8]
    - max_sequences: optional safety cap override
    """
    if max_sequences is None:
        max_sequences = MAX_SEQUENCES_DEFAULT

    # Build universe using Explorer-V2 rule
    sequences = build_combinatorial_universe_from_blocks(blocks)

    # Apply safety cap
    if len(sequences) > max_sequences:
        sequences = sequences[:max_sequences]

    if not sequences:
        print("No sequences generated; nothing to visualize.")
        return

    # Feature vectors
    features = np.array([sequence_to_feature_vector(seq) for seq in sequences])

    # PCA → 2D
    pca = PCA(n_components=2)
    coords = pca.fit_transform(features)

    # Orientation normalization using the input blocks as anchor
    coords = normalize_orientation(coords, sequences, blocks)

    # Plot
    plt.figure(figsize=(8, 8))
    plt.scatter(coords[:, 0], coords[:, 1], s=10, alpha=0.7)

    # Title for quick visual context
    title_blocks = ".".join(str(b) for b in blocks)
    plt.title(f"Explorer-V2: {title_blocks}")

    # Save PNG
    outname = f"explorer_{'-'.join(str(b) for b in blocks)}.png"
    plt.savefig(outname, dpi=200)
    print(f"Saved {outname}")
    plt.close()


# ============================================================
# CLI entry point
# ============================================================

def parse_args(argv):
    parser = argparse.ArgumentParser(
        description="Explorer-V2 visualizer: block-based universe embedding"
    )

    parser.add_argument(
        "blocks",
        nargs="+",
        help="Block list, e.g. 4 6 8",
    )

    parser.add_argument(
        "--max",
        dest="max_sequences",
        type=int,
        default=None,
        help="Optional safety cap for number of sequences (default 250000)",
    )

    return parser.parse_args(argv)


if __name__ == "__main__":
    args = parse_args(sys.argv[1:])

    try:
        blocks = [int(x) for x in args.blocks]
    except ValueError:
        print("All blocks must be integers, e.g.: python -m src.viz.explorer_visual 4 6 8")
        sys.exit(1)

    visualize_blocks(blocks, args.max_sequences)
