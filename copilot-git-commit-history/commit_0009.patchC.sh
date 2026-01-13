# src/viz/explorer_combinatorics.py:

# explorer_combinatorics.py
#
# Explorer-V2 Combinatorics Engine
# --------------------------------
# Given an input block list (e.g. [4,6,8]), generate all multiplicative
# combinations of any subset of blocks, keep the rest separate, and output
# all permutations of each resulting block list.
#
# This exactly reproduces the behaviour of the original Explorer visualizer.


import itertools


def all_groupings(blocks):
    """
    Generate all ways to group the blocks into subsets.
    Example: [4,6,8] ->
        [[4],[6],[8]]
        [[4,6],[8]]
        [[4,8],[6]]
        [[6,8],[4]]
        [[4,6,8]]
    """
    n = len(blocks)
    results = []

    # We represent groupings using partitions of indices.
    # For n blocks, generate all ways to assign each block to a group ID.
    # Example for n=3:
    #   [0,1,2] -> group IDs [0,0,0], [0,0,1], [0,1,0], [0,1,1], [0,1,2], etc.
    #
    # We restrict group IDs to be in non-decreasing order to avoid duplicates.
    def generate_partitions(i, current, max_group):
        if i == n:
            results.append(current.copy())
            return
        for g in range(max_group + 1):
            current.append(g)
            generate_partitions(i + 1, current, max_group)
            current.pop()
        current.append(max_group + 1)
        generate_partitions(i + 1, current, max_group + 1)
        current.pop()

    generate_partitions(0, [], -1)

    # Convert group ID assignments into actual groupings
    groupings = []
    for assignment in results:
        groups = {}
        for idx, g in enumerate(assignment):
            groups.setdefault(g, []).append(blocks[idx])
        groupings.append(list(groups.values()))

    return groupings


def multiply_groups(grouping):
    """
    Given a grouping like [[4],[6,8]], multiply each group:
        [4] -> 4
        [6,8] -> 48
    Returns a list like [4,48].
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
    Main Explorer-V2 universe generator.
    Takes an input block list (e.g. [4,6,8]) and returns all multiplicative
    combinations with all permutations.
    """
    universe = set()

    # 1. Generate all groupings
    groupings = all_groupings(blocks)

    # 2. Multiply each grouping
    multiplied = [multiply_groups(g) for g in groupings]

    # 3. Generate all permutations of each result
    for seq in multiplied:
        for perm in set(itertools.permutations(seq)):
            universe.add(perm)

    # Convert tuples to lists
    return [list(u) for u in universe]
