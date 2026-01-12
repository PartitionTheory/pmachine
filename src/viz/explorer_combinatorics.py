# src/viz/explorer_combinatorics.py

from itertools import permutations

def prime_factors(n):
    """Return prime factors of n with multiplicity."""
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


def all_partitions_of_sequence(seq):
    """
    Generate all ways to insert separators between elements.
    For length n, there are 2^(n-1) partitions.
    """
    n = len(seq)
    if n == 0:
        return []

    partitions = []
    for mask in range(1 << (n - 1)):
        group = [[seq[0]]]
        for i in range(1, n):
            if mask & (1 << (i - 1)):
                group.append([seq[i]])
            else:
                group[-1].append(seq[i])
        partitions.append(group)
    return partitions


def prod(lst):
    """Simple product helper."""
    result = 1
    for x in lst:
        result *= x
    return result


def collapse_partition_to_sequence(partition):
    """Multiply inside each group to get a block sequence."""
    return tuple(prod(group) for group in partition)


# ---------------------------------------------------------
# VERSION B: Explorer-style “single-peak” structural filter
# ---------------------------------------------------------
def is_single_peak(seq):
    """
    Explorer keeps sequences where:
      - all blocks are equal, OR
      - exactly one block differs from the others.
    """
    values = list(seq)
    unique = set(values)

    # Case 1: all equal
    if len(unique) == 1:
        return True

    # Case 2: exactly two distinct values
    if len(unique) == 2:
        # Count occurrences
        a, b = unique
        count_a = values.count(a)
        count_b = values.count(b)

        # One value must occur exactly once
        if count_a == 1 or count_b == 1:
            return True

    return False


def build_combinatorial_universe(N):
    """
    Reconstruct Explorer's combinatorial universe:
      - prime factor expansion
      - permutations
      - partitions
      - collapse
      - deduplicate
      - remove fully collapsed (N,)
      - Explorer-style single-peak filtering (Version B)
    """
    factors = prime_factors(N)
    n = len(factors)

    perms = set(permutations(factors, n))
    universe = set()

    for p in perms:
        partitions = all_partitions_of_sequence(list(p))
        for part in partitions:
            seq = collapse_partition_to_sequence(part)
            universe.add(seq)

    # Remove fully collapsed (N,)
    if (N,) in universe:
        universe.remove((N,))

    # Apply Explorer's structural filter
    filtered = [seq for seq in universe if is_single_peak(seq)]

    return sorted(filtered)


# Optional CLI for direct testing
if __name__ == "__main__":
    import sys
    if len(sys.argv) < 2:
        print("Usage: python -m src.viz.explorer_combinatorics N")
        sys.exit(1)

    N = int(sys.argv[1])
    universe = build_combinatorial_universe(N)

    print(f"Combinatorial universe for {N}:")
    for seq in universe:
        print(seq)
