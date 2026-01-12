#!/usr/bin/env python3

import sys
from pathlib import Path

import h5py
import numpy as np
import numpy.typing as npt


def format_recursive(arr: npt.NDArray[np.bool_], indent_level: int):
    indent = "  " * indent_level

    if arr.ndim == 1:
        # Format 1D packed bits without spaces or brackets
        array_str = np.array2string(
            arr.astype(int),
            separator="",
            max_line_width=np.inf,
            threshold=np.inf,
            formatter={"int": lambda x: str(x)},
        ).strip("[]")[::-1]  # Reverse it since MSB must be at index 0.
        return f"{indent}{arr.size}'b{array_str}"

    # If more than one element along current dim, multiline + indent
    if arr.shape[0] > 1:
        nested = ",\n".join(format_recursive(sub, indent_level + 1) for sub in arr)
        return f"{indent}'{{\n{nested}\n{indent}}}"

    # Single element along current dim, inline (no extra newline)
    nested = ", ".join(format_recursive(sub, 0).strip() for sub in arr)
    return f"{indent}'{{ {nested} }}"


def format_sv_array(name: str, array: npt.NDArray[np.bool_]) -> str:
    *unpacked_dims, packed_dim = np.shape(array)  # Unpack dims, last is packed.
    unpacked_dims_str = "".join([f"[{d}]" for d in unpacked_dims])

    return f"parameter bit [{packed_dim - 1}:0] {name}_WEIGHTS{unpacked_dims_str} = {format_recursive(array, 0)};"


def read_weights(filepath: Path) -> dict[str, npt.NDArray[np.bool_]]:
    file = h5py.File(filepath.resolve(), "r")
    try:
        conv_1 = file.get("quant_conv2d/quant_conv2d/kernel:0")
        if conv_1 is None:
            raise ValueError("No 'quant_conv2d/kernel:0' dataset found in the file.")

        conv_2 = file.get("quant_conv2d_1/quant_conv2d_1/kernel:0")
        if conv_2 is None:
            raise ValueError("No 'quant_conv2d_1/kernel:0' dataset found in the file.")

        dense = file.get("quant_dense/quant_dense/kernel:0")
        if dense is None:
            raise ValueError("No 'quant_dense/kernel:0' dataset found in the file.")
    except ValueError as e:
        file.close()
        raise e

    quantise = np.vectorize(lambda x: True if x > 0 else False)
    weights = {
        "CONV_1": quantise(conv_1[:]),
        "CONV_2": quantise(conv_2[:]),
        "DENSE": np.transpose(quantise(dense[:])),
    }

    return weights


def write_weights(filepath: Path, weights: dict[str, npt.NDArray[np.bool_]]):
    file = open(filepath.resolve(), "w")
    for name, data in weights.items():
        lines = format_sv_array(name, data)
        file.write(lines)
        file.write("\n\n")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python parse-weights.py <filename>", file=sys.stderr)
        sys.exit(1)

    input_filepath = Path(sys.argv[1])
    try:
        weights = read_weights(input_filepath)

        script_dir = Path(__file__).parent
        output_filepath = script_dir / "../include/weights.svh"
        write_weights(output_filepath, weights)
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)

    print(f"SystemVerilog weights successfully written to '{output_filepath}'.")
