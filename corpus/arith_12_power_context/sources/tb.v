module tb;
  wire [15:0] unary_then_power;
  wire [15:0] negative_of_power;
  wire [15:0] unary_signed_then_power;
  wire [15:0] signed_cast_power;
  wire [15:0] small_signed_cast_power;
  wire [15:0] wide_negative_power;

  power_context_dut u_dut(
    .unary_then_power(unary_then_power),
    .negative_of_power(negative_of_power),
    .unary_signed_then_power(unary_signed_then_power),
    .signed_cast_power(signed_cast_power),
    .small_signed_cast_power(small_signed_cast_power),
    .wide_negative_power(wide_negative_power)
  );

  initial begin
    #0 begin
      $display("OBS power_context unary_then_power=%h", unary_then_power);
      $display("OBS power_context negative_of_power=%h", negative_of_power);
      $display("OBS power_context unary_signed_then_power=%h", unary_signed_then_power);
      $display("OBS power_context signed_cast_power=%h", signed_cast_power);
      $display("OBS power_context small_signed_cast_power=%h", small_signed_cast_power);
      $display("OBS power_context wide_negative_power=%h", wide_negative_power);
    end
    $finish;
  end
endmodule
