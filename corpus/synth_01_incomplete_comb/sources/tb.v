module tb;
  reg a;
  reg b;
  wire y;

  dut u_dut(.a(a), .b(b), .y(y));

  initial begin
    $display("OBS initial a=%b b=%b y=%b", a, b, y);
    a = 1'b0;
    b = 1'b0;
    #1 $display("OBS hold_unselected a=%b b=%b y=%b", a, b, y);
    a = 1'b1;
    b = 1'b1;
    #1 $display("OBS selected a=%b b=%b y=%b", a, b, y);
    a = 1'b0;
    #1 $display("OBS held_again a=%b b=%b y=%b", a, b, y);
    $finish;
  end
endmodule
