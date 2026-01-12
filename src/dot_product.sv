// https://sushscience.wordpress.com/2017/10/01/understanding-binary-neural-networks/
module dot_product #(
    parameter  int INPUT_WIDTH = 3,
    localparam int OutputWidth = $clog2(INPUT_WIDTH) + 1  // +1 for sign bit.
) (
    input  wire [INPUT_WIDTH-1:0] u,
    input  wire [INPUT_WIDTH-1:0] v,
    output reg  [OutputWidth-1:0] y
);
  localparam int NumOnesWidth = OutputWidth - 1;  // -1 because unsigned.

  wire [ INPUT_WIDTH-1:0] xnor_output;
  wire [NumOnesWidth-1:0] num_ones;

  assign xnor_output = u ^~ v;

  pop_count #(
      .INPUT_WIDTH($size(xnor_output))
  ) pop_count_inst (
      .x(xnor_output),
      .y(num_ones)
  );

  always_comb begin
    y = (num_ones << 1) - INPUT_WIDTH[OutputWidth-1:0];
  end
endmodule
