#!/usr/bin/env python3
import sys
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
    fig, axes = plt.subplots(4, 8, figsize=(12, 6))
    for idx, block in enumerate(blocks):
        row = idx // 8
        col = idx % 8
        ax = axes[row, col]
        ax.imshow(block, cmap="gray")
        ax.axis("off")
    plt.tight_layout()
    plt.savefig("blocks_grid.png", dpi=300)
    print("Image saved to blocks_grid.png")


if __name__ == "__main__":
    blocks = read_blocks()
    plot_blocks(blocks)
