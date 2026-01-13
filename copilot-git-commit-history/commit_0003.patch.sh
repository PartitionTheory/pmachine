cat > src/canonical_tree.py << 'EOF'
"""
canonical_tree.py

Core engine for the pmachine: the Prime / Composite Factor Arrangement Universe.

This module implements:

- prime factorisation of sequences
- construction of the static factor-arrangement universe for a given seed
  (all sequences sharing the same prime signature, with bounded block count)
- basic compositeness metric (kappa)
- a dynamic graph over the universe using merge/split/permute moves
- a real time-to-prime computation over that dynamic graph
"""

from __future__ import annotations

from collections import Counter, deque
from math import prod, isqrt
from typing import Iterable, List, Sequence, Set, Tuple, Dict

SequenceTuple = Tuple[int, ...]


# ----------------------------------------------------------------------
# Basic number theory utilities
# ----------------------------------------------------------------------
def is_prime(n: int) -> bool:
    """Return True if n is prime (n >= 2), False otherwise."""
    if n < 2:
        return False
    if n in (2, 3):
        return True
    if n % 2 == 0:
        return False
    limit = isqrt(n)
    d = 3
    while d <= limit:
        if n % d == 0:
            return False
        d += 2
    return True


def prime_factors(n: int) -> List[int]:
    """Return the multiset of prime factors of n as a list."""
    if n < 2:
        raise ValueError(f"Cannot factorise n < 2: {n}")
    factors: List[int] = []
    # factor out 2
    while n % 2 == 0:
        factors.append(2)
        n //= 2
    # odd factors
    p = 3
    limit = isqrt(n)
    while p <= limit and n > 1:
        while n % p == 0:
            factors.append(p)
            n //= p
            limit = isqrt(n)
        p += 2
    if n > 1:
        factors.append(n)
    return factors


def prime_signature(seq: Sequence[int]) -> Counter:
    """
    Return the prime signature (multiset of prime factors) for an integer sequence.
    """
    sig: Counter = Counter()
    for a in seq:
        for p in prime_factors(a):
            sig[p] += 1
    return sig


# ----------------------------------------------------------------------
# Combinatorial helpers for static universe construction
# ----------------------------------------------------------------------
def _partitions_indices(indices: List[int], k: int) -> Iterable[List[List[int]]]:
    """
    Generate all partitions of `indices` into exactly k non-empty labelled blocks.

    This is exponential in the number of primes and is intended for small
    signatures, which matches early pmachine use.
    """
    if k == 1:
        yield [indices]
        return
    if len(indices) == k:
        yield [[i] for i in indices]
        return

    first, *rest = indices

    # case 1: first gets its own new block
    for sub in _partitions_indices(rest, k - 1):
        yield [[first]] + sub

    # case 2: first joins any existing block
    for sub in _partitions_indices(rest, k):
        for i in range(k):
            new_blocks = [block[:] for block in sub]
            new_blocks[i].append(first)
            yield new_blocks


def _unique_permutations(seq: SequenceTuple) -> Set[SequenceTuple]:
    """
    Generate all unique permutations of a sequence with possible duplicates.
    """
    if len(seq) <= 1:
        return {seq}
    counts = Counter(seq)
    result: Set[SequenceTuple] = set()

    def backtrack(path: List[int]) -> None:
        if len(path) == len(seq):
            result.add(tuple(path))
            return
        for value in list(counts.keys()):
            if counts[value] == 0:
                continue
            counts[value] -= 1
            path.append(value)
            backtrack(path)
            path.pop()
            counts[value] += 1

    backtrack([])
    return result


def _possible_splits(value: int) -> Set[Tuple[int, int]]:
    """
    Return all factor pairs (a, b) with a >= 2, b >= 2 and a * b == value.

    This is used to define split moves (inverse of merges).
    """
    splits: Set[Tuple[int, int]] = set()
    for a in range(2, int(value ** 0.5) + 1):
        if value % a == 0:
            b = value // a
            if b >= 2:
                splits.add((a, b))
                splits.add((b, a))
    return splits


# ----------------------------------------------------------------------
# CanonicalTree
# ----------------------------------------------------------------------
class CanonicalTree:
    """
    CanonicalTree

    For a given seed sequence S0, this class constructs:

    1) The static Prime / Composite Factor Arrangement Universe:
       - All sequences whose combined prime factors match the seed's
         prime signature.
       - The number of blocks (sequence length) is bounded:
             2 <= len(S) <= len(S0)
       - Order of blocks matters; permutations are included.

    2) A dynamic graph over that universe using:
       - merge moves (merge adjacent blocks into their product)
       - split moves (factor a block into two factors)
       - permutation moves (swap adjacent blocks)

    The universe is stored in `self.universe` as a set of tuples.
    The dynamic adjacency is stored in `self.adjacency`.
    """

    def __init__(self, seed: Sequence[int]) -> None:
        if not seed:
            raise ValueError("Seed sequence must be non-empty.")
        if any(a < 2 for a in seed):
            raise ValueError("All elements of the seed must be >= 2.")

        self.seed: SequenceTuple = tuple(seed)
        self.max_blocks: int = len(self.seed)
        self.signature: Counter = prime_signature(self.seed)

        # Expand the signature into an explicit prime list, sorted for determinism.
        self.prime_list: List[int] = []
        for p, count in sorted(self.signature.items()):
            self.prime_list.extend([p] * count)

        # Static universe: all valid factor-arrangement sequences.
        self.universe: Set[SequenceTuple] = set()
        self._build_universe()

        # Dynamic graph over the universe.
        self.adjacency: Dict[SequenceTuple, Set[SequenceTuple]] = {}
        self._build_dynamics()

    # ------------------------------------------------------------------
    # Universe construction
    # ------------------------------------------------------------------
    def _build_universe(self) -> None:
        """
        Build the static factor-arrangement universe for the seed.

        For each k in [2, max_blocks], we:
        - partition the prime indices into k blocks
        - map each block to the product of its primes
        - generate all unique permutations of those block products
        """
        n_primes = len(self.prime_list)
        indices = list(range(n_primes))

        for k in range(2, self.max_blocks + 1):
            for partition in _partitions_indices(indices, k):
                block_values: List[int] = []
                for block in partition:
                    primes_for_block = [self.prime_list[i] for i in block]
                    block_values.append(prod(primes_for_block))
                base_seq = tuple(block_values)
                for perm in _unique_permutations(base_seq):
                    self.universe.add(perm)

    # ------------------------------------------------------------------
    # Dynamic graph construction (merge / split / permute)
    # ------------------------------------------------------------------
    def _build_dynamics(self) -> None:
        """
        Build an undirected adjacency map over the static universe using
        local merge, split, and adjacent-swap moves.

        This is designed to reproduce the rotational symmetries and
        bounded orbitals seen in the Explorer.
        """
        # Initialize adjacency sets
        for node in self.universe:
            self.adjacency[node] = set()

        for seq in self.universe:
            neighbors: Set[SequenceTuple] = set()
            length = len(seq)

            # 1) Permutation: swap adjacent blocks
            if length >= 2:
                for i in range(length - 1):
                    new_seq = list(seq)
                    new_seq[i], new_seq[i + 1] = new_seq[i + 1], new_seq[i]
                    candidate = tuple(new_seq)
                    if candidate in self.universe and candidate != seq:
                        neighbors.add(candidate)

            # 2) Merge: merge adjacent blocks into their product
            if length > 2:  # merging reduces block count by 1; must stay >= 2
                for i in range(length - 1):
                    merged_value = seq[i] * seq[i + 1]
                    new_seq = seq[:i] + (merged_value,) + seq[i + 2:]
                    if 2 <= len(new_seq) <= self.max_blocks and new_seq in self.universe:
                        neighbors.add(new_seq)

            # 3) Split: split a block into two factors
            if length < self.max_blocks:  # splitting increases block count by 1
                for i, value in enumerate(seq):
                    for a, b in _possible_splits(value):
                        new_seq = seq[:i] + (a, b) + seq[i + 1:]
                        if 2 <= len(new_seq) <= self.max_blocks and new_seq in self.universe:
                            neighbors.add(new_seq)

            # Update adjacency (undirected)
            for nb in neighbors:
                self.adjacency[seq].add(nb)
                self.adjacency[nb].add(seq)

    # ------------------------------------------------------------------
    # Metrics and queries
    # ------------------------------------------------------------------
    @staticmethod
    def kappa(seq: Sequence[int]) -> float:
        """
        Compositeness ratio: (# composite elements) / (length of sequence).
        """
        if not seq:
            raise ValueError("Cannot compute kappa of an empty sequence.")
        length = len(seq)
        composites = sum(1 for x in seq if not is_prime(x))
        return composites / length

    def neighbors(self, seq: Sequence[int]) -> Set[SequenceTuple]:
        """
        Return the dynamic neighbors of `seq` under the merge/split/permute rules.
        """
        key = tuple(seq)
        if key not in self.adjacency:
            raise ValueError("Sequence is not in this universe.")
        return set(self.adjacency[key])

    def time_to_prime(self, start: Sequence[int]) -> int:
        """
        Compute the minimal number of dynamic steps from `start` to any prime-only
        sequence, where a step is a merge/split/permute move along the adjacency.

        Returns:
        - 0  if start is already prime-only
        - N  (>=1) for finite time-to-prime
        - -1 if no prime-only state is reachable (infinite / trapped orbit)
        """
        start_tuple = tuple(start)
        if start_tuple not in self.universe:
            raise ValueError("Start sequence is not in this universe.")

        # If already prime-only
        if all(is_prime(x) for x in start_tuple):
            return 0

        # Precompute prime-only nodes
        prime_only_nodes = {node for node in self.universe if all(is_prime(x) for x in node)}
        if not prime_only_nodes:
            return -1

        # BFS over the dynamic graph
        visited: Set[SequenceTuple] = set()
        queue: deque[Tuple[SequenceTuple, int]] = deque()
        queue.append((start_tuple, 0))
        visited.add(start_tuple)

        while queue:
            node, dist = queue.popleft()
            if node in prime_only_nodes and dist > 0:
                return dist
            for nb in self.adjacency[node]:
                if nb not in visited:
                    visited.add(nb)
                    queue.append((nb, dist + 1))

        return -1
EOF
