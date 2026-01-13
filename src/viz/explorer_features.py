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
