module tb;
  reg clk;
  reg [7:0] d;
  wire [7:0] q;

  same_block_nba_dut u_dut(.clk(clk), .d(d), .q(q));

  initial begin
    clk = 1'b0;
    d = 8'ha5;
    #1 clk = 1'b1;
    #1 $display("OBS same_block_nba q=%h", q);
    $finish;
  end
endmodule
