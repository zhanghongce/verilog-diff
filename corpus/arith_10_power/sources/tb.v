module tb;
  wire [15:0] power_positive;
  wire [15:0] power_zero;
  wire [15:0] power_negative_exponent;
  wire [15:0] power_negative_base;
  wire [15:0] power_precedence;
  wire [15:0] power_right_assoc;

  power_dut u_dut(
    .power_positive(power_positive),
    .power_zero(power_zero),
    .power_negative_exponent(power_negative_exponent),
    .power_negative_base(power_negative_base),
    .power_precedence(power_precedence),
    .power_right_assoc(power_right_assoc)
  );

  initial begin
    #0 begin
      $display("OBS power power_positive=%h", power_positive);
      $display("OBS power power_zero=%h", power_zero);
      $display("OBS power power_negative_exponent=%h", power_negative_exponent);
      $display("OBS power power_negative_base=%h", power_negative_base);
      $display("OBS power power_precedence=%h", power_precedence);
      $display("OBS power power_right_assoc=%h", power_right_assoc);
    end
    $finish;
  end
endmodule
