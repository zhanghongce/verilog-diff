module tb;
  reg [7:0] a;
  wire [7:0] y;

  no_implicit_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'ha5;
    #0 $display("OBS none y=%h", y);
    $finish;
  end
endmodule
