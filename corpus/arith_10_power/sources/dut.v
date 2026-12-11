module power_dut(
  output wire [15:0] power_positive,
  output wire [15:0] power_zero,
  output wire [15:0] power_negative_exponent,
  output wire [15:0] power_negative_base,
  output wire [15:0] power_precedence,
  output wire [15:0] power_right_assoc
);
  assign power_positive = 8'd2 ** 3;
  assign power_zero = 8'd2 ** 0;
  assign power_negative_exponent = 8'd2 ** -4'sd1;
  assign power_negative_base = $signed(-8'sd2) ** 3;
  assign power_precedence = -8'd2 ** 2;
  assign power_right_assoc = 8'd2 ** 3 ** 2;
endmodule
