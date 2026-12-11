module shift_boundary_dut(
  output wire [7:0] left_by_8,
  output wire [7:0] left_by_9,
  output wire [7:0] left_by_32,
  output wire [7:0] right_by_8,
  output wire [7:0] right_by_9,
  output wire [7:0] arithmetic_right_by_8,
  output wire [7:0] arithmetic_right_by_9,
  output wire [7:0] left_by_negative,
  output wire [7:0] arithmetic_right_by_negative
);
  assign left_by_8 = 8'ha5 << 8;
  assign left_by_9 = 8'ha5 << 9;
  assign left_by_32 = 8'ha5 << 32;
  assign right_by_8 = 8'ha5 >> 8;
  assign right_by_9 = 8'ha5 >> 9;
  assign arithmetic_right_by_8 = $signed(8'ha5) >>> 8;
  assign arithmetic_right_by_9 = $signed(8'ha5) >>> 9;
  assign left_by_negative = 8'ha5 << -4'sd1;
  assign arithmetic_right_by_negative = $signed(8'ha5) >>> -4'sd1;
endmodule
