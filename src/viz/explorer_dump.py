import sys
import argparse

from .explorer_combinatorics import build_combinatorial_universe_from_blocks


def parse_args(argv):
    parser = argparse.ArgumentParser(
        description="Dump Explorer-V2 combinatorial universe for given blocks."
    )

    parser.add_argument(
        "blocks",
        nargs="+",
        help="Block list, e.g. 2 2 3 3 or 3 3 3",
    )

    return parser.parse_args(argv)


def main():
    args = parse_args(sys.argv[1:])

    try:
        blocks = [int(x) for x in args.blocks]
    except ValueError:
        print("All blocks must be integers.")
        sys.exit(1)

    universe = build_combinatorial_universe_from_blocks(blocks)

    print(f"Input blocks: {blocks}")
    print(f"Universe size: {len(universe)}")
    print("Sequences:")
    for seq in sorted(universe):
        print("  " + ".".join(str(x) for x in seq))


if __name__ == "__main__":
    main()
