module tb;
  reg [7:0] a;
  wire [7:0] y;

  use_before_reg_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'ha5;
    #0 $display("OBS before_reg y=%h", y);
    $finish;
  end
endmodule
