module tb;
  reg a;
  reg b;
  reg c;
  reg d;

  initial begin
    a = 1'b0;
    b = 1'b0;
    c = 1'b0;
    d = 1'b0;

    a <= 1'b1;
    b <= a;
    c = 1'b1;
    d = c;

    $display("OBS immediate a=%b b=%b c=%b d=%b", a, b, c, d);
    #0 $display("OBS inactive a=%b b=%b c=%b d=%b", a, b, c, d);
    #1 $display("OBS settled a=%b b=%b c=%b d=%b", a, b, c, d);
    $finish;
  end
endmodule
