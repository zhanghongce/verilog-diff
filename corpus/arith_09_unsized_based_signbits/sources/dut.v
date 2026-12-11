module unsized_based_dut(
  output wire [63:0] top_bit_zero,
  output wire [63:0] top_bit_one,
  output wire [63:0] all_ones,
  output wire [63:0] sized_top_bit_one,
  output wire [63:0] parameter_unsized_high,
  output wire [63:0] parameter_unsized_ones,
  output wire [63:0] unsized_plus_zero,
  output wire [63:0] parameter_plus_zero,
  output wire unsized_lt_signed_zero,
  output wire sized_lt_signed_zero
);
  parameter PARAM_UNSIZED_HIGH = 'h80000000;
  parameter PARAM_UNSIZED_ONES = 'hffffffff;

  assign top_bit_zero = 'h7fffffff;
  assign top_bit_one = 'h80000000;
  assign all_ones = 'hffffffff;
  assign sized_top_bit_one = 32'h80000000;
  assign parameter_unsized_high = PARAM_UNSIZED_HIGH;
  assign parameter_unsized_ones = PARAM_UNSIZED_ONES;
  assign unsized_plus_zero = 'h80000000 + 64'd0;
  assign parameter_plus_zero = PARAM_UNSIZED_HIGH + 64'd0;
  assign unsized_lt_signed_zero = 'hffffffff < 64'sd0;
  assign sized_lt_signed_zero = 32'hffffffff < 64'sd0;
endmodule
