python - << 'EOF'
from src.viz.explorer_combinatorics import build_combinatorial_universe_from_blocks

blocks = [2,2,3,3]   # or [3,3,3], [4,6,8], etc.
universe = build_combinatorial_universe_from_blocks(blocks)

print("Count:", len(universe))
for seq in sorted(universe):
    print(seq)
EOF
