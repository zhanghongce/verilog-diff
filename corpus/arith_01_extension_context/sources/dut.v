module arith_extend_dut(
  input signed [7:0] s8,
  input wire [7:0] u8,
  output wire [15:0] from_signed_whole,
  output wire [15:0] from_unsigned_whole,
  output wire [15:0] from_signed_part,
  output wire [15:0] from_unsigned_part,
  output wire [15:0] from_concat_signed,
  output wire [15:0] from_zeropad,
  output wire [15:0] signed_add_context,
  output wire [15:0] mixed_add_context
);
  assign from_signed_whole = s8;
  assign from_unsigned_whole = u8;
  assign from_signed_part = s8[7:0];
  assign from_unsigned_part = u8[7:0];
  assign from_concat_signed = $signed({s8});
  assign from_zeropad = {8'b0, u8};
  assign signed_add_context = s8 + 8'sd1;
  assign mixed_add_context = s8 + u8;
endmodule
