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


def build_combinatorial_universe(N):
    """
    Final Explorer-accurate reconstruction:
      - prime factor expansion
      - permutations
      - partitions
      - collapse
      - deduplicate
      - remove fully collapsed (N,)
      - keep everything else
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

    return sorted(universe)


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
