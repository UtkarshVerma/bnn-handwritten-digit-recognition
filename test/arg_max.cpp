#include <verilated.h>

#include <cassert>
#include <iostream>

#include "Varg_max.h"

int main(const int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = new Varg_max;

    dut->data[0] = 0;
    dut->data[1] = 1;
    dut->data[2] = 4;
    dut->data[3] = 2;
    dut->eval();
    assert(dut->max_index == 2 && "Max index output mismatch");


    dut->data[0] = 0;
    dut->data[1] = 4;
    dut->data[2] = 1;
    dut->data[3] = 2;
    dut->eval();
    assert(dut->max_index == 1 && "Max index output mismatch");

    std::cout << "All tests passed!" << std::endl;

    delete dut;
    return 0;
}
