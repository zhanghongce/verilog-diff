module tb;
  reg clk;
  reg [7:0] d;
  wire [7:0] q;

  constant_for_seq_dut u_dut(.clk(clk), .d(d), .q(q));

  initial begin
    clk = 1'b0;
    d = 8'h96;
    #1 clk = 1'b1;
    #1 $display("OBS constant_for_seq q=%h", q);
    $finish;
  end
endmodule
