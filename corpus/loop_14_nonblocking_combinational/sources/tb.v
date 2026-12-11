module tb;
  reg [7:0] a;
  wire [7:0] y;

  loop_nba_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'h96;
    #1 $display("OBS loop_nba y=%h", y);
    $finish;
  end
endmodule
