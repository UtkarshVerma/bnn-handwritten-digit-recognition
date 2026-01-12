# Hawaii — BNN ASIC Design

> **Note:** The name "Hawaii" is derived from **HW4AI** (Hardware for AI).

A Binary Neural Network (BNN) ASIC design for MNIST digit classification,
prototyped on FPGA. This project implements a convolutional neural network in
SystemVerilog where weights and activations are binarized (+1/-1), enabling
efficient hardware implementation using XNOR and popcount operations.

The design was synthesized using Cadence Genus for ASIC metrics and validated
on FPGA using Xilinx Vivado.

## Team Members (Group 7)

- Simon Gustafsson
- Utkarsh Verma
- Esther Saller
- Shreya Chopra
- Nicolas Barker
- Supriya Penki

## Project Structure

```
├── src/                    # SystemVerilog source files
│   ├── bnn.sv              # Top-level BNN module
│   ├── conv_layer.sv       # Binary convolutional layer
│   ├── dense_layer.sv      # Binary dense/fully-connected layer
│   ├── flatten_layer.sv    # Flatten 3D to 1D
│   ├── dot_product.sv      # Binary dot product (XNOR + popcount)
│   ├── pop_count.sv        # Population count
│   └── arg_max.sv          # Argmax for classification output
├── test/                   # Testbenches and C++ verification
├── include/                # Header files (weights, test images)
├── weights/                # Trained model weights
├── scripts/                # Python scripts for weight parsing
├── hawaii/                 # Vivado project files
├── main.ipynb              # Jupyter notebook for training the BNN
└── Makefile                # Build system for simulation
```

## Prerequisites

- **Simulation**: [Verilator](https://verilator.org/) or [Icarus Verilog](http://iverilog.icarus.com/)
- **ASIC Synthesis**: [Cadence Genus](https://www.cadence.com/en_US/home/tools/digital-design-and-signoff/synthesis/genus-synthesis-solution.html)
- **FPGA Prototyping**: [Vivado](https://www.xilinx.com/products/design-tools/vivado.html)
- **Training**: Python 3.10 with [uv](https://docs.astral.sh/uv/) package manager

## Quick Start

### 1. Install Dependencies

```console
uv sync
```

### 2. Training (Optional)

Open `main.ipynb` in VS Code and select `.venv` as the Jupyter kernel:

```console
code .
```

The notebook trains a BNN using [Larq](https://larq.dev/) and exports weights.

### 3. Simulation

Run all testbenches:

```console
make
```

Run a specific module test:

```console
make MODULE=conv_layer test
```

### 4. FPGA Prototyping (Vivado)

Open the Vivado project to flash the design onto an FPGA:

```console
cd hawaii
vivado hawaii.xpr
```

### 5. ASIC Synthesis (Genus)

ASIC synthesis was performed using Cadence Genus to obtain area, power, and
timing metrics. See the report for detailed synthesis results.

## Architecture

The BNN consists of:

1. **Conv Layer 1**: 8 binary filters (3×3), stride 2
2. **Conv Layer 2**: 32 binary filters (3×3), stride 2
3. **Flatten Layer**: Reshape to 1D vector
4. **Dense Layer**: Fully connected to 10 outputs
5. **Argmax**: Select predicted digit (0-9)

All layers use binary weights and activations, computed via:
- **XNOR**: Binary multiplication
- **Popcount**: Sum of matching bits

### Key Optimizations

- **XNOR + Popcount**: Replaces traditional multiply-accumulate (MAC) units
- **Batch normalization folding**: BN parameters folded into quantization thresholds
- **Strided convolutions**: Replaces max pooling to simplify hardware

## Results

| Metric                | Value      |
| --------------------- | ---------- |
| Accuracy              | 91.5%      |
| Latency per Inference | 10.6 ns    |
| Energy per Inference  | 3.36 nJ    |
| Power                 | 317.5 mW   |
| Area                  | 397.5 kµm² |
| Trainable Parameters  | 13,900     |

## NVIDIA GPU Support

To use TensorFlow with GPU acceleration, ensure CUDA and cuDNN are installed on
the host machine.
