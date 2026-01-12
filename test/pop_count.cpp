#include <verilated.h>

#include <cassert>
#include <iostream>

#include "Vpop_count.h"

int main(const int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = new Vpop_count;

    dut->x = 0b111;
    dut->eval();
    assert(dut->y == 3 && "Pop count output mismatch");

    dut->x = 0b001;
    dut->eval();
    assert(dut->y == 1 && "Pop count output mismatch");

    dut->x = 0b101;
    dut->eval();
    assert(dut->y == 2 && "Pop count output mismatch");

    std::cout << "All tests passed!" << std::endl;

    delete dut;
    return 0;
}
