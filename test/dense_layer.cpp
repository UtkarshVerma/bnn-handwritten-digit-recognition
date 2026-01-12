#include <verilated.h>

#include <cassert>
#include <iostream>

#include "Vdense_layer.h"

int main(const int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = new Vdense_layer;

    dut->weights[0] = 0b111;
    dut->weights[1] = 0b000;
    dut->x = 0b111;
    dut->eval();
    assert(dut->outputs == 0b01 && "Dense layer output mismatch");

    dut->weights[0] = 0b000;
    dut->weights[1] = 0b111;
    dut->x = 0b111;
    dut->eval();
    assert(dut->outputs == 0b10 && "Dense layer output mismatch");

    // In case of same output values, the one that comes first should be
    // considered.
    dut->weights[0] = 0b111;
    dut->weights[1] = 0b111;
    dut->x = 0b000;
    dut->eval();
    assert(dut->outputs == 0b01 && "Dense layer output mismatch");

    std::cout << "All tests passed!" << std::endl;

    delete dut;
    return 0;
}
