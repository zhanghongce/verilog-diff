module tb;
  reg select;
  reg [7:0] a;
  reg [7:0] b;
  wire [7:0] y;

  exclusive_always_dut u_dut(.select(select), .a(a), .b(b), .y(y));

  initial begin
    a = 8'ha5;
    b = 8'h5a;
    select = 1'b1;
    #1 $display("OBS select_a y=%h", y);
    select = 1'b0;
    #1 $display("OBS select_b y=%h", y);
    $finish;
  end
endmodule
