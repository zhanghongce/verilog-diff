module implicit_select_dut(
  input wire [7:0] a,
  output wire [7:0] y
);
  assign implicit_bus[3:0] = a[3:0];
  assign implicit_bus[7:4] = a[7:4];
  assign y = implicit_bus;
endmodule
