module width_dut #(
  parameter integer WIDTH = 4
) (
  input wire [WIDTH-1:0] i,
  output wire [WIDTH-1:0] o
);
  assign o = i;
endmodule
