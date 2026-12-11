module tb;
  wire [63:0] decimal_minus_one;
  wire [63:0] unsized_based;
  wire [63:0] signed_32;
  wire [63:0] signed_8;
  wire [63:0] unsigned_8;
  wire [63:0] unary_negated_8;

  literal_extension_dut u_dut(
    .decimal_minus_one(decimal_minus_one),
    .unsized_based(unsized_based),
    .signed_32(signed_32),
    .signed_8(signed_8),
    .unsigned_8(unsigned_8),
    .unary_negated_8(unary_negated_8)
  );

  initial begin
    #0 begin
      $display("OBS literals decimal_minus_one=%h", decimal_minus_one);
      $display("OBS literals unsized_based=%h", unsized_based);
      $display("OBS literals signed_32=%h", signed_32);
      $display("OBS literals signed_8=%h", signed_8);
      $display("OBS literals unsigned_8=%h", unsigned_8);
      $display("OBS literals unary_negated_8=%h", unary_negated_8);
    end
    $finish;
  end
endmodule
