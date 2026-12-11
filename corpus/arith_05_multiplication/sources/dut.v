module multiply_dut(
  input wire [7:0] a,
  input wire [7:0] b,
  output wire [15:0] mul_context,
  output wire [15:0] mul_self,
  output wire [15:0] mul_wide,
  output wire [15:0] mul_unsized,
  output wire [15:0] mul_signed
);
  assign mul_context = a * b;
  assign mul_self = {8'b0, (a * b)};
  assign mul_wide = {8'b0, a} * {8'b0, b};
  assign mul_unsized = a * 8;
  assign mul_signed = $signed(a) * $signed(b);
endmodule
