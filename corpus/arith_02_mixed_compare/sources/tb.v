module tb;
  reg signed [7:0] s;
  reg [7:0] u;
  wire lt_same_width;
  wire lt_wide_unsigned;
  wire lt_both_signed;
  wire eq_explicit_signed;
  wire lt_explicit_mixed;
  wire lt_neg_vs_9;
  wire lt_neg_vs_129;
  wire lt_signed_129;

  mixed_compare_dut u_dut(
    .s(s),
    .u(u),
    .lt_same_width(lt_same_width),
    .lt_wide_unsigned(lt_wide_unsigned),
    .lt_both_signed(lt_both_signed),
    .eq_explicit_signed(eq_explicit_signed),
    .lt_explicit_mixed(lt_explicit_mixed),
    .lt_neg_vs_9(lt_neg_vs_9),
    .lt_neg_vs_129(lt_neg_vs_129),
    .lt_signed_129(lt_signed_129)
  );

  initial begin
    s = 8'h80;
    u = 8'h01;
    #0 begin
      $display("OBS mixed lt_same_width=%b", lt_same_width);
      $display("OBS mixed lt_wide_unsigned=%b", lt_wide_unsigned);
      $display("OBS mixed lt_both_signed=%b", lt_both_signed);
      $display("OBS mixed eq_explicit_signed=%b", eq_explicit_signed);
      $display("OBS mixed lt_explicit_mixed=%b", lt_explicit_mixed);
      $display("OBS mixed lt_neg_vs_9=%b", lt_neg_vs_9);
      $display("OBS mixed lt_neg_vs_129=%b", lt_neg_vs_129);
      $display("OBS mixed lt_signed_129=%b", lt_signed_129);
    end
    $finish;
  end
endmodule
