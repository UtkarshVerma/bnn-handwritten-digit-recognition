module arg_max #(
    parameter  int INPUT_WIDTH = 4,
    parameter  int INPUT_COUNT = 4,
    localparam int OutputWidth = $clog2(INPUT_COUNT)
) (
    input [INPUT_WIDTH-1:0] data[INPUT_COUNT],
    output reg [OutputWidth-1:0] max_index
);
  reg [INPUT_WIDTH-1:0] max_value;

  always_comb begin
    max_value = data[0];
    max_index = 0;

    for (int i = 1; i < INPUT_COUNT; ++i) begin
      if ($signed(data[i]) > $signed(max_value)) begin
        max_value = data[i];
        max_index = i[OutputWidth-1:0];
      end
    end
  end
endmodule

