////////////////////////////////////////////////////////////////////////////////////
//// Company: 
//// Engineer: 
//// 
//// Create Date: 06/10/2025 03:21:02 PM
//// Design Name: 
//// Module Name: bnn_tb
//// Project Name: 
//// Target Devices: 
//// Tool Versions: 
//// Description: 
//// 
//// Dependencies: 
//// 
//// Revision:
//// Revision 0.01 - File Created
//// Additional Comments:
//// 
////////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps
`include "../../../../include/images.svh"

import images::*;

module bnn_tb;
  localparam NUM_TEST_IMAGES = $size(TEST_IMAGES);

  logic [27:0] image [28];
  logic [3:0]  label;
  logic [9:0]  outputs;
  integer      correct_predictions = 0;


  // Instantiate DUT
  bnn dut (
    .image(image),
    .outputs(outputs)
  );
  
  
  // Test all images
  initial begin
    for (int image_index = 0; image_index < NUM_TEST_IMAGES; image_index++) begin
      // Assign the image and label from the consolidated arrays
      for (int i = 0; i < 28; i++) begin
        image[i] = TEST_IMAGES[image_index][i];
      end
      label = TEST_LABELS[image_index];

      #5; // Wait for DUT to compute

      if (outputs[label]) begin
        correct_predictions++;
      end
    end
    $display("\n--------------------------------");
    $display("Test Summary: %0d/%0d correct (%2.1f%%)", correct_predictions, NUM_TEST_IMAGES, (real'(correct_predictions) / NUM_TEST_IMAGES) * 100.0);
    $display("--------------------------------\n");
    $finish;
  end

endmodule
