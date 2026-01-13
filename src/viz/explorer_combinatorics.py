# explorer_combinatorics.py
#
# Explorer-V2 combinatorics engine (pairwise merges)
# --------------------------------------------------
# Given an input block list (e.g. [2, 2, 3, 3]), generate all configurations
# obtained by:
#   - choosing any set of disjoint pairs of positions (a matching),
#   - multiplying each pair into a single block,
#   - leaving unpaired positions as singletons,
#   - and then taking all distinct permutations of the resulting multiset.
#
# This matches the observed Explorer V1 behaviour:
#   2.2.3.3 -> 21 sequences
#   3.3.3   -> 3 sequences (3.3.3, 3.9, 9.3)
#   4.6.8   -> patterns like 4.6.8, 4.48, 24.8, 32.6, 6.32, 48.4, ...
#

import itertools


def _generate_matchings(n):
    """
    Generate all matchings (collections of disjoint pairs) on positions
    {0, 1, ..., n-1}. Each matching is represented as a list of pairs,
    where each pair is a tuple (i, j) with i < j.
    """
    matchings = []

    used = [False] * n
    current_pairs = []

    def backtrack(start):
        # Find first unused index
        i = -1
        for k in range(n):
            if not used[k]:
                i = k
                break

        # If all used, we have a complete matching
        if i == -1:
            matchings.append(list(current_pairs))
            return

        # Option 1: leave i unmatched (singleton)
        used[i] = True
        backtrack(i + 1)
        used[i] = False

        # Option 2: pair i with any j > i that is unused
        for j in range(i + 1, n):
            if not used[j]:
                used[i] = used[j] = True
                current_pairs.append((i, j))
                backtrack(j + 1)
                current_pairs.pop()
                used[i] = used[j] = False

    backtrack(0)
    return matchings


def build_combinatorial_universe_from_blocks(blocks):
    """
    Main Explorer-V2 combinatorics function (pairwise merges).

    Input:
        blocks: list of integers, e.g. [2, 2, 3, 3] or [3, 3, 3].

    Output:
        A list of sequences (list[int]), each representing one configuration
        reachable by merging disjoint pairs and permuting the resulting blocks.
    """
    n = len(blocks)
    universe = set()

    if n == 0:
        return []

    matchings = _generate_matchings(n)

    for matching in matchings:
        # Start with all indices as singles
        used = [False] * n
        groups = []

        # Add pairs as groups
        for i, j in matching:
            groups.append([blocks[i], blocks[j]])
            used[i] = used[j] = True

        # Add remaining singles
        for idx in range(n):
            if not used[idx]:
                groups.append([blocks[idx]])

        # Multiply within each group
        merged = []
        for g in groups:
            prod = 1
            for x in g:
                prod *= x
            merged.append(prod)

        # Add all distinct permutations of the multiset
        for perm in set(itertools.permutations(merged)):
            universe.add(perm)

    # Convert tuples to lists
    return [list(seq) for seq in universe]
