module tb;
  reg clk;
  reg d;
  wire q;

  uninitialized_dut u_dut(.clk(clk), .d(d), .q(q));

  initial begin
    clk = 1'b0;
    d = 1'b0;
    #0 $display("OBS initial_register q=%b", q);
    $finish;
  end
endmodule
