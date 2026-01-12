module conv_layer #(
    parameter integer inputSize = 28,
    parameter integer filterSize = 3,
    parameter integer filterCount = 8,
    parameter integer inputCount = 1,
    parameter integer stride = 2,
    parameter integer outputSize = ((inputSize - filterSize) / stride) + 1
) (
    input  wire inputMatrix [ inputCount][ inputSize][ inputSize],
    input  wire [filterCount-1:0] filterMatrix[filterSize][filterSize][inputCount],
    output wire outputMatrix[filterCount][outputSize][outputSize]
    // output wire [filterSize*filterSize*inputCount-1:0] intermediateFilter[filterCount],
    // output wire [inputCount*filterSize*filterSize-1:0] intermediateArray [ outputSize] [outputSize],
    // output wire [$clog2(filterSize * filterSize * inputCount):0] dot_products [filterCount][outputSize][outputSize]
);
  wire signed [$clog2(filterSize * filterSize * inputCount):0] dot_products [filterCount][outputSize][outputSize];

  genvar input_n, filter_n, filter_x, filter_y;
  genvar output_x, output_y;
  wire [inputCount*filterSize*filterSize-1:0] intermediateArray [ outputSize] [outputSize];
  wire [filterSize*filterSize*inputCount-1:0] intermediateFilter[filterCount];

  generate
    // Flatten each of the `filterCount` filters into a 1D vector.
    // This is done once per filter, outside the main convolution loops.
    for (filter_n = 0; filter_n < filterCount; filter_n = filter_n + 1) begin : g_filter_flatten
      for (input_n = 0; input_n < inputCount; input_n = input_n + 1) begin : g_input_n_filt
        for (filter_x = 0; filter_x < filterSize; filter_x = filter_x + 1) begin : g_filter_x_filt
          for (filter_y = 0; filter_y < filterSize; filter_y = filter_y + 1) begin : g_filter_y_filt
            // Use the same flattening logic as the input window for a correct dot product.
            assign intermediateFilter[filter_n][input_n * filterSize * filterSize + filter_x * filterSize + filter_y] = filterMatrix[filter_x][filter_y][input_n][filter_n];
          end
        end
      end
    end

    // Slide the window over the input matrix.
    for (output_x = 0; output_x < outputSize; output_x = output_x + 1) begin : g_output_x
      for (output_y = 0; output_y < outputSize; output_y = output_y + 1) begin : g_output_y
        // At each position, flatten the 3D input window into a 1D vector.
        for (input_n = 0; input_n < inputCount; input_n = input_n + 1) begin : g_input_n_arr
          for (filter_x = 0; filter_x < filterSize; filter_x = filter_x + 1) begin : g_filter_x_arr
            for (filter_y = 0; filter_y < filterSize; filter_y = filter_y + 1) begin : g_filter_y_arr
              assign intermediateArray[output_x][output_y][input_n * filterSize * filterSize + filter_x * filterSize + filter_y] = inputMatrix[input_n][output_x * stride + filter_x][output_y * stride + filter_y];
            end
          end
        end

        // Perform dot product of the input window with each filter.
        for (filter_n = 0; filter_n < filterCount; filter_n = filter_n + 1) begin : g_dot_product
          dot_product #(
              .INPUT_WIDTH(filterSize * filterSize * inputCount)
          ) prod (
              .u(intermediateFilter[filter_n]),
              .v(intermediateArray[output_x][output_y]),
              .y(dot_products[filter_n][output_x][output_y])
          );

          assign outputMatrix[filter_n][output_x][output_y] = ($signed(dot_products[filter_n][output_x][output_y]) >= 0) ? 1'b1 : 1'b0;
        end
      end
    end
  endgenerate
endmodule
