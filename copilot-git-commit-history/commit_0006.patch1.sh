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
- orbit and cycle analysis:
  - connected components (SCCs in this undirected graph)
  - seed-reachable cycles
  - attractor identification
  - time-to-prime over the dynamic graph
- metrics and export helpers for visualisation
"""

from __future__ import annotations

from collections import Counter, deque
from math import prod, isqrt
from typing import Iterable, List, Sequence, Set, Tuple, Dict, Any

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

    1) The static Prime / Composite Factor Arrangement Universe.
    2) A dynamic graph over that universe (merge / split / permute).
    3) Analysis tools:
       - connected components
       - seed-reachable cycles
       - attractor components
       - time-to-prime
    4) Metrics and export helpers for external analysis / visualisation.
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
            if length > 2:
                for i in range(length - 1):
                    merged_value = seq[i] * seq[i + 1]
                    new_seq = seq[:i] + (merged_value,) + seq[i + 2:]
                    if 2 <= len(new_seq) <= self.max_blocks and new_seq in self.universe:
                        neighbors.add(new_seq)

            # 3) Split: split a block into two factors
            if length < self.max_blocks:
                for i, value in enumerate(seq):
                    for a, b in _possible_splits(value):
                        new_seq = seq[:i] + (a, b) + seq[i + 1:]
                        if 2 <= len(new_seq) <= self.max_blocks and new_seq in self.universe:
                            neighbors.add(new_seq)

            for nb in neighbors:
                self.adjacency[seq].add(nb)
                self.adjacency[nb].add(seq)

    # ------------------------------------------------------------------
    # Metrics and basic queries
    # ------------------------------------------------------------------
    @staticmethod
    def kappa(seq: Sequence[int]) -> float:
        if not seq:
            raise ValueError("Cannot compute kappa of an empty sequence.")
        length = len(seq)
        composites = sum(1 for x in seq if not is_prime(x))
        return composites / length

    def neighbors(self, seq: Sequence[int]) -> Set[SequenceTuple]:
        key = tuple(seq)
        if key not in self.adjacency:
            raise ValueError("Sequence is not in this universe.")
        return set(self.adjacency[key])

    # ------------------------------------------------------------------
    # Orbit and component analysis
    # ------------------------------------------------------------------
    def connected_component(self, start: Sequence[int]) -> Set[SequenceTuple]:
        start_t = tuple(start)
        if start_t not in self.universe:
            raise ValueError("Start sequence is not in this universe.")
        visited: Set[SequenceTuple] = set()
        stack = [start_t]
        while stack:
            node = stack.pop()
            if node in visited:
                continue
            visited.add(node)
            for nb in self.adjacency[node]:
                if nb not in visited:
                    stack.append(nb)
        return visited

    def all_components(self) -> List[Set[SequenceTuple]]:
        components: List[Set[SequenceTuple]] = []
        visited: Set[SequenceTuple] = set()
        for node in self.universe:
            if node in visited:
                continue
            comp = self.connected_component(node)
            components.append(comp)
            visited.update(comp)
        return components

    # ------------------------------------------------------------------
    # Seed-reachable cycle detection (Option A2)
    # ------------------------------------------------------------------
    def reachable_cycles(self, start: Sequence[int]) -> List[List[SequenceTuple]]:
        start_t = tuple(start)
        if start_t not in self.universe:
            raise ValueError("Start sequence is not in this universe.")

        component = self.connected_component(start_t)
        nodes = sorted(component)
        index_of: Dict[SequenceTuple, int] = {n: i for i, n in enumerate(nodes)}

        cycles_norm: Set[Tuple[SequenceTuple, ...]] = set()

        def normalise_cycle(cycle: List[SequenceTuple]) -> Tuple[SequenceTuple, ...]:
            if cycle[0] == cycle[-1]:
                cycle_core = cycle[:-1]
            else:
                cycle_core = cycle[:]
            k = len(cycle_core)
            rotations = []
            for i in range(k):
                rot = cycle_core[i:] + cycle_core[:i]
                rotations.append(rot)
            min_rot = min(rotations)
            rev_core = list(reversed(cycle_core))
            rev_rots = []
            for i in range(k):
                rot = rev_core[i:] + rev_core[:i]
                rev_rots.append(rot)
            min_rev = min(rev_rots)
            best = min(min_rot, min_rev)
            return tuple(best)

        def dfs(current: SequenceTuple, start_node: SequenceTuple, visited_path: List[SequenceTuple]) -> None:
            for nb in self.adjacency[current]:
                if nb not in component:
                    continue
                if len(visited_path) > 1 and nb == start_node:
                    cycle = visited_path[:]
                    cycle.append(start_node)
                    norm = normalise_cycle(cycle)
                    cycles_norm.add(norm)
                elif nb not in visited_path and index_of[nb] >= index_of[start_node]:
                    visited_path.append(nb)
                    dfs(nb, start_node, visited_path)
                    visited_path.pop()

        for node in nodes:
            dfs(node, node, [node])

        return [list(c) for c in cycles_norm]

    # ------------------------------------------------------------------
    # Attractors
    # ------------------------------------------------------------------
    def attractor_components(self) -> List[Set[SequenceTuple]]:
        return self.all_components()

    # ------------------------------------------------------------------
    # Time-to-prime
    # ------------------------------------------------------------------
    def time_to_prime(self, start: Sequence[int]) -> int:
        start_tuple = tuple(start)
        if start_tuple not in self.universe:
            raise ValueError("Start sequence is not in this universe.")

        if all(is_prime(x) for x in start_tuple):
            return 0

        prime_only_nodes = {node for node in self.universe if all(is_prime(x) for x in node)}
        if not prime_only_nodes:
            return -1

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

    # ------------------------------------------------------------------
    # Global metrics
    # ------------------------------------------------------------------
    def universe_stats(self) -> Dict[str, Any]:
        """
        Return high-level statistics about this universe and its dynamics.
        Suitable for printing or JSON export.
        """
        num_nodes = len(self.universe)
        degrees = [len(self.adjacency[n]) for n in self.universe]
        num_edges = sum(degrees) // 2
        block_lengths = [len(n) for n in self.universe]
        num_prime_only = sum(1 for n in self.universe if all(is_prime(x) for x in n))
        components = self.all_components()
        comp_sizes = [len(c) for c in components]

        return {
            "seed": list(self.seed),
            "max_blocks": self.max_blocks,
            "prime_signature": dict(self.signature),
            "num_nodes": num_nodes,
            "num_edges": num_edges,
            "degree_min": min(degrees) if degrees else 0,
            "degree_max": max(degrees) if degrees else 0,
            "degree_avg": (sum(degrees) / num_nodes) if num_nodes else 0.0,
            "block_len_min": min(block_lengths) if block_lengths else 0,
            "block_len_max": max(block_lengths) if block_lengths else 0,
            "block_len_counts": dict(Counter(block_lengths)),
            "num_prime_only": num_prime_only,
            "num_components": len(components),
            "component_sizes": sorted(comp_sizes),
        }

    def degree_stats(self) -> Dict[int, int]:
        """
        Return a histogram of degrees: {degree: count_of_nodes_with_that_degree}.
        """
        degrees = [len(self.adjacency[n]) for n in self.universe]
        return dict(Counter(degrees))

    # ------------------------------------------------------------------
    # Export helpers for visualisation
    # ------------------------------------------------------------------
    def export_graph(self) -> Dict[str, Any]:
        """
        Export the full dynamic graph to a JSON-serialisable structure.

        Format:
        {
          "nodes": [{"id": "2.2.3.2", "seq": [2,2,3,2], "kappa": 0.75, "prime_only": false}, ...],
          "edges": [{"source": "2.2.3.2", "target": "4.3.2"}, ...],
          "seed": [..],
          "prime_signature": {...}
        }
        """
        def key_for(seq: SequenceTuple) -> str:
            return ".".join(str(x) for x in seq)

        nodes_data = []
        for n in sorted(self.universe):
            nodes_data.append(
                {
                    "id": key_for(n),
                    "seq": list(n),
                    "kappa": float(self.kappa(n)),
                    "prime_only": bool(all(is_prime(x) for x in n)),
                    "block_len": len(n),
                }
            )

        edges_set: Set[Tuple[str, str]] = set()
        for a in self.universe:
            a_key = key_for(a)
            for b in self.adjacency[a]:
                b_key = key_for(b)
                if a_key < b_key:
                    edges_set.add((a_key, b_key))
                elif b_key < a_key:
                    edges_set.add((b_key, a_key))

        edges_data = [{"source": s, "target": t} for (s, t) in sorted(edges_set)]

        return {
            "seed": list(self.seed),
            "prime_signature": dict(self.signature),
            "max_blocks": self.max_blocks,
            "nodes": nodes_data,
            "edges": edges_data,
        }

    def export_orbit(self, start: Sequence[int]) -> Dict[str, Any]:
        """
        Export the connected component containing `start` as a JSON-serialisable graph.
        Same format as export_graph, but restricted to the orbit.
        """
        comp = self.connected_component(start)

        def key_for(seq: SequenceTuple) -> str:
            return ".".join(str(x) for x in seq)

        nodes_data = []
        for n in sorted(comp):
            nodes_data.append(
                {
                    "id": key_for(n),
                    "seq": list(n),
                    "kappa": float(self.kappa(n)),
                    "prime_only": bool(all(is_prime(x) for x in n)),
                    "block_len": len(n),
                }
            )

        edges_set: Set[Tuple[str, str]] = set()
        for a in comp:
            a_key = key_for(a)
            for b in self.adjacency[a]:
                if b not in comp:
                    continue
                b_key = key_for(b)
                if a_key < b_key:
                    edges_set.add((a_key, b_key))
                elif b_key < a_key:
                    edges_set.add((b_key, a_key))

        edges_data = [{"source": s, "target": t} for (s, t) in sorted(edges_set)]

        return {
            "seed": list(self.seed),
            "prime_signature": dict(self.signature),
            "max_blocks": self.max_blocks,
            "start": list(start),
            "nodes": nodes_data,
            "edges": edges_data,
        }
EOF
