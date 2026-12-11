module tb;
  reg [7:0] numerator;
  reg [7:0] zero;
  reg [7:0] quotient;
  reg [7:0] remainder;
  reg signed [7:0] signed_numerator;
  reg signed [7:0] signed_quotient;

  initial begin
    numerator = 8'd10;
    zero = 8'd0;
    signed_numerator = -8'sd10;
    quotient = numerator / zero;
    remainder = numerator % zero;
    signed_quotient = signed_numerator / $signed(zero);
    $display("OBS unsigned_divide=%h", quotient);
    $display("OBS unsigned_modulo=%h", remainder);
    $display("OBS signed_divide=%h", signed_quotient);
    $finish;
  end
endmodule
