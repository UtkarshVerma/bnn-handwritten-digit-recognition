// Flatten an [Z][Y][X] dimensional array in a row-major order.
// This is the same as what Keras does with the Flatten layer.
// https://keras.io/api/layers/reshaping_layers/flatten/
module flatten_layer #(
    parameter int X = 4,
    parameter int Y = 3,
    parameter int Z = 2
) (
    input wire x[Z][Y][X],
    output wire [Z*Y*X-1:0] y
);
  // During training, the convolution output is of the shape [X][Y][Z], but in
  // the HDL, it has been changed to [Z][X][Y]. Therefore, make up for this
  // inconsistency here and ensure the flattened output conforms to the
  // Python version.
  generate
    for (genvar k = 0; k < Z; k = k + 1) begin : g_z
      for (genvar j = 0; j < Y; j = j + 1) begin : g_y
        for (genvar i = 0; i < X; i = i + 1) begin : g_x
          assign y[j*Z*Y+i*Z+k] = x[k][j][i];
        end
      end
    end
  endgenerate
endmodule
