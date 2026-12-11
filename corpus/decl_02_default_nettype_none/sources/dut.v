`default_nettype none
module no_implicit_dut(
  input wire [7:0] a,
  output wire [7:0] y
);
  assign y = implicit_signal;
  assign implicit_signal = a;
endmodule
`default_nettype wire
