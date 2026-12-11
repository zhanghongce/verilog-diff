module tb;
  reg signed [7:0] a;
  reg signed [7:0] b;
  reg signed [7:0] quotient;
  reg signed [7:0] remainder;
  reg signed [7:0] shifted;

  initial begin
    a = -8'sd7;
    b = 8'sd3;
    quotient = a / b;
    remainder = a % b;
    shifted = a >>> 1;
    $display("OBS signed_div=%0d/%0d=%0d", a, b, quotient);
    $display("OBS signed_mod=%0d%%%0d=%0d", a, b, remainder);
    $display("OBS signed_ashr=%h", shifted);
    $display("OBS signed_compare=%b", a < b);
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
