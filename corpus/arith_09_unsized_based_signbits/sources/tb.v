module tb;
  wire [63:0] top_bit_zero;
  wire [63:0] top_bit_one;
  wire [63:0] all_ones;
  wire [63:0] sized_top_bit_one;
  wire [63:0] parameter_unsized_high;
  wire [63:0] parameter_unsized_ones;
  wire [63:0] unsized_plus_zero;
  wire [63:0] parameter_plus_zero;
  wire unsized_lt_signed_zero;
  wire sized_lt_signed_zero;

  unsized_based_dut u_dut(
    .top_bit_zero(top_bit_zero),
    .top_bit_one(top_bit_one),
    .all_ones(all_ones),
    .sized_top_bit_one(sized_top_bit_one),
    .parameter_unsized_high(parameter_unsized_high),
    .parameter_unsized_ones(parameter_unsized_ones),
    .unsized_plus_zero(unsized_plus_zero),
    .parameter_plus_zero(parameter_plus_zero),
    .unsized_lt_signed_zero(unsized_lt_signed_zero),
    .sized_lt_signed_zero(sized_lt_signed_zero)
  );

  initial begin
    #0 begin
      $display("OBS signbits top_bit_zero=%h", top_bit_zero);
      $display("OBS signbits top_bit_one=%h", top_bit_one);
      $display("OBS signbits all_ones=%h", all_ones);
      $display("OBS signbits sized_top_bit_one=%h", sized_top_bit_one);
      $display("OBS signbits parameter_unsized_high=%h", parameter_unsized_high);
      $display("OBS signbits parameter_unsized_ones=%h", parameter_unsized_ones);
      $display("OBS signbits unsized_plus_zero=%h", unsized_plus_zero);
      $display("OBS signbits parameter_plus_zero=%h", parameter_plus_zero);
      $display("OBS signbits unsized_lt_signed_zero=%b", unsized_lt_signed_zero);
      $display("OBS signbits sized_lt_signed_zero=%b", sized_lt_signed_zero);
    end
    $finish;
  end
endmodule
