#src/viz/explorer_combinatorics.py
# explorer_combinatorics.py
#
# Explorer-V2 "adjacency-merge" style combinatorics engine
# --------------------------------------------------------
# Given an input block list (e.g. [4, 6, 8]), generate all ways
# to group the blocks into subsets, multiply within each subset,
# and then include all permutations of the resulting block lists.
#
# This matches the observed behaviour:
#   4.6.8 -> 4.6.8, 4.48, 24.8, 4.8.6, 32.6, ...
#   1.1.1.1 -> 1.1, 1.1.1, 1.1.1.1, ...
#
# Blocks are treated as values to be multiplied within a group,
# but the engine itself is purely combinatorial on positions.


import itertools


def _generate_partitions(n):
    """
    Generate all set partitions of {0, 1, ..., n-1} encoded as group-ID
    assignments in non-decreasing order. This avoids duplicates like
    [0,1,0] vs [1,2,1]; we always normalize to something like [0,1,0].
    """
    results = []

    def backtrack(i, current, max_group):
        if i == n:
            results.append(current.copy())
            return

        # Assign to an existing group
        for g in range(max_group + 1):
            current.append(g)
            backtrack(i + 1, current, max_group)
            current.pop()

        # Start a new group
        current.append(max_group + 1)
        backtrack(i + 1, current, max_group + 1)
        current.pop()

    backtrack(0, [], -1)
    return results


def _assign_groups(blocks, assignment):
    """
    Given blocks and a group-ID assignment, return a list of groups,
    each group being a list of block values to be multiplied.
    """
    groups = {}
    for idx, g in enumerate(assignment):
        groups.setdefault(g, []).append(blocks[idx])
    # groups keys are 0..k in some order; we just return values
    return list(groups.values())


def _multiply_groups(grouping):
    """
    Multiply each group into a single block.
    Example:
        [[4], [6, 8]] -> [4, 48]
    """
    result = []
    for group in grouping:
        prod = 1
        for x in group:
            prod *= x
        result.append(prod)
    return result


def build_combinatorial_universe_from_blocks(blocks):
    """
    Main Explorer-V2 combinatorics function.

    Input:
        blocks: list of integers, e.g. [4, 6, 8] or [1, 1, 1, 1]

    Output:
        A list of block sequences (each a list of ints), representing all
        distinct merged configurations and their permutations.

    This matches the intuitive behaviour:
        - All ways to "merge" blocks by grouping positions.
        - Within each group, values are multiplied.
        - The resulting list of products is then permuted in all distinct ways.
    """
    n = len(blocks)
    universe = set()

    if n == 0:
        return []

    # 1. Generate all partitions of positions
    assignments = _generate_partitions(n)

    # 2. For each partition, build groups and multiply them
    for assignment in assignments:
        grouping = _assign_groups(blocks, assignment)
        merged = _multiply_groups(grouping)

        # 3. For each merged configuration, add all distinct permutations
        for perm in set(itertools.permutations(merged)):
            universe.add(perm)

    # Convert tuples to lists for downstream use
    return [list(seq) for seq in universe]
