module implicit_net_dut(
  input wire [7:0] a,
  output wire [7:0] y
);
  assign y = implicit_signal;
  assign implicit_signal = a;
endmodule
