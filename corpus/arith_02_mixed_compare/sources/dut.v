module mixed_compare_dut(
  input signed [7:0] s,
  input wire [7:0] u,
  output wire lt_same_width,
  output wire lt_wide_unsigned,
  output wire lt_both_signed,
  output wire eq_explicit_signed,
  output wire lt_explicit_mixed,
  output wire lt_neg_vs_9,
  output wire lt_neg_vs_129,
  output wire lt_signed_129
);
  assign lt_same_width = s < u;
  assign lt_wide_unsigned = s < 16'd1;
  assign lt_both_signed = s < $signed(16'sd1);
  assign eq_explicit_signed = s == $signed(u);
  assign lt_explicit_mixed = $signed(s) < $unsigned(8'd1);
  assign lt_neg_vs_9 = s < 8'd9;
  assign lt_neg_vs_129 = s < 8'd129;
  assign lt_signed_129 = s < $signed(8'd129);
endmodule
