module tb;
  reg signed [7:0] s8;
  reg [7:0] u8;
  wire [15:0] from_signed_whole;
  wire [15:0] from_unsigned_whole;
  wire [15:0] from_signed_part;
  wire [15:0] from_unsigned_part;
  wire [15:0] from_concat_signed;
  wire [15:0] from_zeropad;
  wire [15:0] signed_add_context;
  wire [15:0] mixed_add_context;

  arith_extend_dut u_dut(
    .s8(s8),
    .u8(u8),
    .from_signed_whole(from_signed_whole),
    .from_unsigned_whole(from_unsigned_whole),
    .from_signed_part(from_signed_part),
    .from_unsigned_part(from_unsigned_part),
    .from_concat_signed(from_concat_signed),
    .from_zeropad(from_zeropad),
    .signed_add_context(signed_add_context),
    .mixed_add_context(mixed_add_context)
  );

  initial begin
    s8 = 8'h80;
    u8 = 8'h01;
    #0 begin
      $display("OBS extension from_signed_whole=%h", from_signed_whole);
      $display("OBS extension from_unsigned_whole=%h", from_unsigned_whole);
      $display("OBS extension from_signed_part=%h", from_signed_part);
      $display("OBS extension from_unsigned_part=%h", from_unsigned_part);
      $display("OBS extension from_concat_signed=%h", from_concat_signed);
      $display("OBS extension from_zeropad=%h", from_zeropad);
      $display("OBS extension signed_add_context=%h", signed_add_context);
      $display("OBS extension mixed_add_context=%h", mixed_add_context);
    end
    $finish;
  end
endmodule
