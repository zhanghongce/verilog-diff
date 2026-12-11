module tri_dut(
  input wire enable,
  input wire data,
  output wire y
);
  assign y = enable ? data : 1'bz;
endmodule
