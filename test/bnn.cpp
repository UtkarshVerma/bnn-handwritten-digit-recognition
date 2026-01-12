#include <verilated.h>

#include <cassert>
#include <cstring>
#include <iostream>

#include "Vbnn.h"
#include "images.h"

int main(const int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = new Vbnn;

    const CData (*images[10])[28] = {
        IMAGE_0, IMAGE_1, IMAGE_2, IMAGE_3, IMAGE_4,
        IMAGE_5, IMAGE_6, IMAGE_7, IMAGE_8, IMAGE_9
    };

    for (int img_idx = 0; img_idx < 10; ++img_idx) {
        for (int i = 0; i < 28; ++i) {
            dut->image[i] = 0;
            for (int j = 0; j < 28; ++j) {
                // The image data in images.h is stored with column 0 as the
                // first element in each row. In the DUT, the image input is a
                // packed vector where bit 27 corresponds to column 0. So, we
                // map column j to bit (27 - j).
                if (images[img_idx][i][j]) {
                    dut->image[i] |= (1 << (27 - j));
                }
            }
        }
        dut->eval();

        int predicted_digit = -1;
        int active_bits = 0;
        for (int i = 0; i < 10; i++) {
            if ((dut->outputs >> i) & 1) {
                predicted_digit = i;
                active_bits++;
            }
        }

        // Assert that the prediction is correct.
        assert(active_bits == 1);
        assert(predicted_digit == img_idx);
    }

    std::cout << "All tests passed!" << std::endl;

    delete dut;
    return 0;
}
