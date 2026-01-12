module pop_count #(
    parameter  int INPUT_WIDTH = 3,
    localparam int OutputWidth = $clog2(INPUT_WIDTH)
) (
    input  wire [INPUT_WIDTH-1:0] x,
    output reg  [OutputWidth-1:0] y
);
  reg [OutputWidth-1:0] counter;

  always_comb begin
    counter = 0;
    for (int i = 0; i < INPUT_WIDTH; ++i) begin
      counter += OutputWidth'(x[i]);
    end

    y = counter;
  end
endmodule

