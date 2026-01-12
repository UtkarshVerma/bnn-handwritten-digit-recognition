#include <verilated.h>

#include <cassert>
#include <cstring>
#include <iostream>

#include "Vflatten_layer.h"

int main(const int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = new Vflatten_layer;

    const CData input[2][3][4] = {
        {
            {1, 0, 1, 1},
            {1, 1, 0, 0},
            {1, 1, 1, 1},
        },
        {
            {1, 0, 1, 0},
            {1, 1, 0, 1},
            {0, 0, 1, 1},
        },
    };
    (void)memcpy(dut->x, input, sizeof(input));
    dut->eval();
    assert(dut->y == 0b000011110101001111110011 &&
           "Flatten layer output mismatch");

    std::cout << "All tests passed!" << std::endl;

    delete dut;
    return 0;
}
