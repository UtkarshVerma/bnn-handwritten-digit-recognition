#include <verilated.h>

#include <cassert>
#include <iostream>

#include "Vdot_product.h"

int main(const int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = new Vdot_product;

    dut->u = 0b111;
    dut->v = 0b111;
    dut->eval();
    assert(dut->y == 3 && "Dot product output mismatch");

    dut->u = 0b111;
    dut->v = 0b000;
    dut->eval();
    assert(dut->y == 0b101 && "Dot product output mismatch"); // 2's complement of -3.

    dut->u = 0b101;
    dut->v = 0b001;
    dut->eval();
    assert(dut->y == 1 && "Dot product output mismatch");

    std::cout << "All tests passed!" << std::endl;

    delete dut;
    return 0;
}
