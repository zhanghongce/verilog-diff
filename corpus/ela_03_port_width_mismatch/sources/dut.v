module width4_dut(
  input wire [3:0] i,
  output wire [3:0] o
);
  assign o = i;
endmodule

module port_top(
  input wire [7:0] in,
  output wire [7:0] out
);
  width4_dut u_dut(.i(in), .o(out));
endmodule
