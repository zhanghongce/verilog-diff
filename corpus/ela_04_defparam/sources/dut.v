module def_width #(
  parameter integer WIDTH = 4
) (
  input wire [WIDTH-1:0] i,
  output wire [WIDTH-1:0] o
);
  assign o = i;
endmodule

module defparam_top(
  input wire [7:0] in,
  output wire [7:0] out
);
  defparam u_dut.WIDTH = 8;
  def_width u_dut(.i(in), .o(out));
endmodule
