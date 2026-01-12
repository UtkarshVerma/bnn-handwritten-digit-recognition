#!/usr/bin/env python3
import sys
import math
import matplotlib.pyplot as plt
import numpy as np


def read_blocks():
    blocks = []
    current_block = []
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        if set(line) == {"-"}:
            if current_block:
                blocks.append(np.array(current_block, dtype=int))
                current_block = []
        else:
            current_block.append(list(map(int, line.split())))
    if current_block:
        blocks.append(np.array(current_block, dtype=int))  # Add the last block
    return blocks


def plot_blocks(blocks):
    num_blocks = len(blocks)

    # Get block shape (assumes all are the same)
    block_height, block_width = blocks[0].shape

    # Determine grid size (as square as possible)
    cols = math.ceil(math.sqrt(num_blocks))
    rows = math.ceil(num_blocks / cols)

    fig, axes = plt.subplots(rows, cols, figsize=(cols * 1.5, rows * 1.5))

    # Flatten axes to a 1D list
    axes = np.array(axes).reshape(-1)

    for idx, block in enumerate(blocks):
        ax = axes[idx]
        ax.imshow(block, cmap="gray")
        ax.axis("off")

    # Turn off unused axes
    for idx in range(len(blocks), len(axes)):
        axes[idx].axis("off")

    plt.tight_layout()
    plt.savefig("blocks_grid.png", dpi=300)
    print(f"Saved {num_blocks} blocks of size {block_height}x{block_width} as blocks_grid.png")


if __name__ == "__main__":
    blocks = read_blocks()
    plot_blocks(blocks)
