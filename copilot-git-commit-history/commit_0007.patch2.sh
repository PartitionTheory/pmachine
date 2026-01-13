cat > src/viz/viz_graph.py << 'EOF'
import json
import sys
import networkx as nx
import matplotlib.pyplot as plt


def load_graph(filename):
    with open(filename, "r", encoding="utf-8") as f:
        return json.load(f)


def main():
    if len(sys.argv) < 3:
        print("Usage: python -m src.viz.viz_graph input.json output.png")
        return

    infile = sys.argv[1]
    outfile = sys.argv[2]

    data = load_graph(infile)

    G = nx.Graph()

    # Add nodes
    for n in data["nodes"]:
        G.add_node(n["id"], kappa=n["kappa"])

    # Add edges
    for e in data["edges"]:
        G.add_edge(e["source"], e["target"])

    # Spring layout
    pos = nx.spring_layout(G, seed=42)

    # Node colours by kappa
    kappas = [G.nodes[n]["kappa"] for n in G.nodes]

    plt.figure(figsize=(10, 8))
    nx.draw_networkx_edges(G, pos, alpha=0.2)
    nodes = nx.draw_networkx_nodes(
        G, pos, node_color=kappas, cmap="plasma", node_size=60
    )
    plt.colorbar(nodes, label="kappa")
    plt.title("Force-Directed Layout of Pmachine Universe")
    plt.axis("off")
    plt.tight_layout()
    plt.savefig(outfile, dpi=200)
    print(f"Wrote graph layout to {outfile}")


if __name__ == "__main__":
    main()
EOF
