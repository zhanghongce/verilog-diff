module tb;
  reg a;
  wire y;

  blackbox_top u_dut(.a(a), .y(y));

  initial begin
    a = 1'b1;
    #0 $display("OBS blackbox y=%b", y);
    $finish;
  end
endmodule
