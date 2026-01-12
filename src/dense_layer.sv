// https://sushscience.wordpress.com/2017/10/01/understanding-binary-neural-networks/
module dense_layer #(
    parameter int INPUT_WIDTH  = 3,
    parameter int OUTPUT_WIDTH = 2
) (
    input  wire [ INPUT_WIDTH-1:0] x,
    input  wire [ INPUT_WIDTH-1:0] weights[OUTPUT_WIDTH],
    output reg  [OUTPUT_WIDTH-1:0] outputs
);
  localparam int DotProductWidth = $clog2(INPUT_WIDTH) + 1;  // +1 for sign bit.

  wire [DotProductWidth-1:0] dot_products[OUTPUT_WIDTH];
  wire [$clog2(OUTPUT_WIDTH)-1:0] max_index;

  generate
    for (genvar i = 0; i < OUTPUT_WIDTH; i++) begin : g_outputs
      dot_product #(
          .INPUT_WIDTH($size(x))
      ) prod (
          .u(weights[i]),
          .v(x),
          .y(dot_products[i])
      );
    end
  endgenerate

  arg_max #(
      .INPUT_COUNT($size(dot_products, 1)),
      .INPUT_WIDTH($size(dot_products, 2))
  ) arg_max_inst (
      .data(dot_products),
      .max_index(max_index)
  );

  assign outputs = 1 << max_index;
endmodule

