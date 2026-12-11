module tb;
  reg [7:0] a;
  wire [7:0] y;

  disable_loop_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'h96;
    #0 $display("OBS disable_loop y=%h", y);
    $finish;
  end
endmodule
