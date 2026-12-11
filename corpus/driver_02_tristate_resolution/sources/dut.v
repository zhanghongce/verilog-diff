module tristate_resolution_dut(
  input wire enable0,
  input wire enable1,
  input wire data0,
  input wire data1,
  output wire y
);
  assign y = enable0 ? data0 : 1'bz;
  assign y = enable1 ? data1 : 1'bz;
endmodule
