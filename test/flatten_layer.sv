`timescale 1ns / 1ps

module tb_flatten_layer;
  localparam integer X = 2;
  localparam integer Y = 3;
  localparam integer Z = 1;

  reg x[Z][Y][X];
  wire [Z*Y*X-1:0] x_flat;

  flatten_layer #(
      .X(X),
      .Y(Y),
      .Z(Z)
  ) uut (
      .x(x),
      .y(x_flat)
  );

  initial begin
    // Dump waveform to file
    $dumpfile("dummy.vcd");
    $dumpvars(0, tb_flatten_layer);

    // Initialize input
    x[0][0][0] = 1; x[0][0][1] = 0;
    x[0][1][0] = 1; x[0][1][1] = 0;
    x[0][2][0] = 1; x[0][2][1] = 0;

    #5;

    // Initialize input
    x[0][0][0] = 0; x[0][0][1] = 1;
    x[0][1][0] = 0; x[0][1][1] = 1;
    x[0][2][0] = 0; x[0][2][1] = 1;

    #5;

    $finish;
  end

endmodule
