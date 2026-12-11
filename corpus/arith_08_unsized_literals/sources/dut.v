module literal_extension_dut(
  output wire [63:0] decimal_minus_one,
  output wire [63:0] unsized_based,
  output wire [63:0] signed_32,
  output wire [63:0] signed_8,
  output wire [63:0] unsigned_8,
  output wire [63:0] unary_negated_8
);
  assign decimal_minus_one = -1;
  assign unsized_based = 'hffffffff;
  assign signed_32 = 32'shffffffff;
  assign signed_8 = 8'shff;
  assign unsigned_8 = 8'hff;
  assign unary_negated_8 = -8'sd1;
endmodule
