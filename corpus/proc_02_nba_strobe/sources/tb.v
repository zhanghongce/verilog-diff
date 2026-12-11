module tb;
  reg a;
  reg b;
  reg c;
  reg d;
  reg done;

  initial begin
    a = 1'b0;
    b = 1'b0;
    c = 1'b0;
    d = 1'b0;
    done = 1'b0;

    a <= 1'b1;
    b <= a;
    done <= 1'b1;
    c = 1'b1;
    d = c;

    $display("OBS active a=%b b=%b c=%b d=%b", a, b, c, d);
  end

  always @(posedge done) begin
    $display("OBS settled a=%b b=%b c=%b d=%b", a, b, c, d);
    $finish;
  end
endmodule
