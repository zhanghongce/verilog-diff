module conditional_unary_dut(
  input wire select,
  input wire [7:0] a,
  input wire [7:0] b,
  output wire [15:0] cond_both_signed,
  output wire [15:0] cond_mixed,
  output wire [15:0] unary_context,
  output wire [15:0] unary_self,
  output wire [15:0] unary_signed_context
);
  assign cond_both_signed = select ? $signed(b) : $signed(a);
  assign cond_mixed = select ? b : $signed(a);
  assign unary_context = -a;
  assign unary_self = {8'd0, -a};
  assign unary_signed_context = -$signed(a);
endmodule
