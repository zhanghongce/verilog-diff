module power_context_dut(
  output wire [15:0] unary_then_power,
  output wire [15:0] negative_of_power,
  output wire [15:0] unary_signed_then_power,
  output wire [15:0] signed_cast_power,
  output wire [15:0] small_signed_cast_power,
  output wire [15:0] wide_negative_power
);
  assign unary_then_power = (-8'd2) ** 2;
  assign negative_of_power = -(8'd2 ** 2);
  assign unary_signed_then_power = (-8'sd2) ** 2;
  assign signed_cast_power = $signed(8'hfe) ** 2;
  assign small_signed_cast_power = $signed(4'h8) ** 3;
  assign wide_negative_power = 16'hfffe ** 2;
endmodule
