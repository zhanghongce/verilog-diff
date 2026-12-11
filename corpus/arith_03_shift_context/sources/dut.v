module shift_context_dut(
  output wire [15:0] context_left,
  output wire [15:0] self_left,
  output wire [15:0] wide_left,
  output wire [15:0] context_arithmetic_right,
  output wire [15:0] self_arithmetic_right,
  output wire [15:0] logical_right,
  output wire [15:0] signed_logical_right,
  output wire [15:0] small_context_arithmetic
);
  assign context_left = 8'hff << 8;
  assign self_left = {8'b0, (8'hff << 8)};
  assign wide_left = 16'h00ff << 8;
  assign context_arithmetic_right = $signed(8'h80) >>> 1;
  assign self_arithmetic_right = {8'b0, ($signed(8'h80) >>> 1)};
  assign logical_right = 8'h80 >> 1;
  assign signed_logical_right = $signed(8'h80) >> 1;
  assign small_context_arithmetic = $signed(4'b1000) >>> 1;
endmodule
