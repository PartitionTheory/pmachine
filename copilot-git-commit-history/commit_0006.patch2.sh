cat > src/cli.py << 'EOF'
"""
cli.py

Simple command-line explorer for the pmachine CanonicalTree engine.

Usage (from repo root):

    python -m src.cli

Commands:

    seed a1 a2 ... an         - set seed and build universe
    universe                  - list all sequences in the universe
    neighbors seq...          - show dynamic neighbors
    info seq...               - show info (kappa, prime-only, signature)
    ttp seq...                - time-to-prime from this sequence
    orbit seq...              - explore connected component under dynamics
    components                - list all connected components (sizes only)
    scc seq...                - list the component containing seq
    cycles seq...             - list seed-reachable cycles in seq's component
    attractors                - list attractor components (sizes only)
    stats                     - show universe/dynamics statistics
    export_graph filename     - export full dynamic graph to JSON
    export_orbit filename seq... - export orbit graph of seq to JSON
    help                      - show help
    quit / exit               - leave the explorer
"""

from __future__ import annotations

import json
from typing import List, Tuple

from .canonical_tree import (
    CanonicalTree,
    is_prime,
    prime_signature,
)


def parse_int_sequence(args: List[str]) -> Tuple[int, ...]:
    if not args:
        raise ValueError("Expected at least one integer.")
    try:
        return tuple(int(a) for a in args)
    except ValueError:
        raise ValueError("All arguments must be integers.")


class PmachineCLI:
    def __init__(self) -> None:
        self.tree: CanonicalTree | None = None

    # --------------------------------------------------------------
    # Command handlers
    # --------------------------------------------------------------
    def cmd_seed(self, args: List[str]) -> None:
        seq = parse_int_sequence(args)
        self.tree = CanonicalTree(seq)
        print(f"Seed set to {seq}")
        print(f"Universe size: {len(self.tree.universe)} states")

    def cmd_universe(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        sorted_universe = sorted(self.tree.universe)
        for s in sorted_universe:
            print(" ".join(str(x) for x in s))
        print(f"Total: {len(sorted_universe)} states")

    def cmd_neighbors(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        seq = parse_int_sequence(args)
        try:
            nbs = self.tree.neighbors(seq)
        except ValueError as e:
            print(e)
            return
        if not nbs:
            print("No neighbors.")
            return
        for s in sorted(nbs):
            print(" ".join(str(x) for x in s))
        print(f"Total neighbors: {len(nbs)}")

    def cmd_info(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        seq = parse_int_sequence(args)
        seq_t = tuple(seq)
        in_universe = seq_t in self.tree.universe
        print(f"Sequence: {seq_t}")
        print(f"In universe: {in_universe}")
        try:
            kappa = self.tree.kappa(seq)
            print(f"kappa: {kappa:.3f}")
        except ValueError as e:
            print(f"kappa: error ({e})")
        prime_only = all(is_prime(x) for x in seq)
        print(f"Prime-only: {prime_only}")
        sig = prime_signature(seq)
        print(f"Prime signature: {dict(sig)}")

    def cmd_ttp(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        seq = parse_int_sequence(args)
        try:
            t = self.tree.time_to_prime(seq)
        except ValueError as e:
            print(e)
            return
        if t < 0:
            print("time-to-prime: infinite (no reachable prime-only state)")
        else:
            print(f"time-to-prime: {t}")

    def cmd_orbit(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        seq = parse_int_sequence(args)
        try:
            comp = self.tree.connected_component(seq)
        except ValueError as e:
            print(e)
            return

        for s in sorted(comp):
            print(" ".join(str(x) for x in s))
        print(f"Orbit size: {len(comp)}")

    def cmd_components(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        comps = self.tree.all_components()
        sizes = sorted(len(c) for c in comps)
        print(f"Components: {len(comps)}")
        print("Sizes:", ", ".join(str(s) for s in sizes))

    def cmd_scc(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        seq = parse_int_sequence(args)
        try:
            comp = self.tree.connected_component(seq)
        except ValueError as e:
            print(e)
            return
        for s in sorted(comp):
            print(" ".join(str(x) for x in s))
        print(f"Component size: {len(comp)}")

    def cmd_cycles(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        seq = parse_int_sequence(args)
        try:
            cycles = self.tree.reachable_cycles(seq)
        except ValueError as e:
            print(e)
            return
        if not cycles:
            print("No cycles found in this component.")
            return
        print(f"Cycles found: {len(cycles)}")
        for cyc in cycles:
            pretty = " -> ".join(".".join(str(x) for x in node) for node in cyc) + " -> ..."
            print(pretty)

    def cmd_attractors(self, args: List[str]) -> None:
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        comps = self.tree.attractor_components()
        sizes = sorted(len(c) for c in comps)
        print(f"Attractor components: {len(comps)}")
        print("Sizes:", ", ".join(str(s) for s in sizes))

    def cmd_stats(self, args: List[str]) -> None:
        """
        stats

        Show universe/dynamics statistics.
        """
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        stats = self.tree.universe_stats()
        print(f"Seed: {stats['seed']}")
        print(f"Prime signature: {stats['prime_signature']}")
        print(f"Max blocks: {stats['max_blocks']}")
        print(f"Nodes: {stats['num_nodes']}")
        print(f"Edges: {stats['num_edges']}")
        print(f"Degree: min={stats['degree_min']}, max={stats['degree_max']}, avg={stats['degree_avg']:.3f}")
        print(
            "Block lengths: min={min}, max={max}, counts={counts}".format(
                min=stats["block_len_min"],
                max=stats["block_len_max"],
                counts=stats["block_len_counts"],
            )
        )
        print(f"Prime-only states: {stats['num_prime_only']}")
        print(f"Components: {stats['num_components']}, sizes={stats['component_sizes']}")

    def cmd_export_graph(self, args: List[str]) -> None:
        """
        export_graph filename

        Export the full dynamic graph to a JSON file.
        """
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        if not args:
            print("Usage: export_graph filename")
            return
        filename = args[0]
        data = self.tree.export_graph()
        try:
            with open(filename, "w", encoding="utf-8") as f:
                json.dump(data, f, indent=2)
            print(f"Wrote graph to {filename}")
        except OSError as e:
            print(f"Error writing file: {e}")

    def cmd_export_orbit(self, args: List[str]) -> None:
        """
        export_orbit filename a1 a2 ... ak

        Export the orbit (connected component) of the given sequence to a JSON file.
        """
        if not self.tree:
            print("No seed set. Use: seed a1 a2 ... an")
            return
        if len(args) < 2:
            print("Usage: export_orbit filename a1 a2 ... ak")
            return
        filename = args[0]
        seq_args = args[1:]
        seq = parse_int_sequence(seq_args)
        try:
            data = self.tree.export_orbit(seq)
        except ValueError as e:
            print(e)
            return
        try:
            with open(filename, "w", encoding="utf-8") as f:
                json.dump(data, f, indent=2)
            print(f"Wrote orbit to {filename}")
        except OSError as e:
            print(f"Error writing file: {e}")

    def cmd_help(self, args: List[str]) -> None:
        print("Commands:")
        print("  seed a1 a2 ... an         - set seed and build universe")
        print("  universe                  - list all sequences in the universe")
        print("  neighbors seq...          - show dynamic neighbors")
        print("  info seq...               - show info (kappa, prime-only, signature)")
        print("  ttp seq...                - time-to-prime from this sequence")
        print("  orbit seq...              - explore connected component under dynamics")
        print("  components                - list all connected components (sizes)")
        print("  scc seq...                - list the component containing seq")
        print("  cycles seq...             - list seed-reachable cycles in the component")
        print("  attractors                - list attractor components (sizes)")
        print("  stats                     - show universe/dynamics statistics")
        print("  export_graph filename     - export full dynamic graph to JSON")
        print("  export_orbit filename seq... - export orbit graph of seq to JSON")
        print("  help                      - show this help")
        print("  quit / exit               - leave the explorer")

    # --------------------------------------------------------------
    # Main loop
    # --------------------------------------------------------------
    def run(self) -> None:
        print("pmachine CLI Explorer")
        print("Type 'help' for commands. 'quit' to exit.")
        while True:
            try:
                line = input("pmachine> ").strip()
            except (EOFError, KeyboardInterrupt):
                print()
                break
            if not line:
                continue
            parts = line.split()
            cmd, args = parts[0], parts[1:]

            if cmd in ("quit", "exit"):
                break
            elif cmd == "seed":
                try:
                    self.cmd_seed(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "universe":
                self.cmd_universe(args)
            elif cmd == "neighbors":
                try:
                    self.cmd_neighbors(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "info":
                try:
                    self.cmd_info(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "ttp":
                try:
                    self.cmd_ttp(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "orbit":
                try:
                    self.cmd_orbit(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "components":
                self.cmd_components(args)
            elif cmd == "scc":
                try:
                    self.cmd_scc(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "cycles":
                try:
                    self.cmd_cycles(args)
                except Exception as e:
                    print(f"Error: {e}")
            elif cmd == "attractors":
                self.cmd_attractors(args)
            elif cmd == "stats":
                self.cmd_stats(args)
            elif cmd == "export_graph":
                self.cmd_export_graph(args)
            elif cmd == "export_orbit":
                self.cmd_export_orbit(args)
            elif cmd == "help":
                self.cmd_help(args)
            else:
                print(f"Unknown command: {cmd}. Type 'help' for a list of commands.")


def main() -> None:
    cli = PmachineCLI()
    cli.run()


if __name__ == "__main__":
    main()
EOF
