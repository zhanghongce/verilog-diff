module tb;
  reg a;
  wire y;

  delay_dut u_dut(.a(a), .y(y));

  initial begin
    a = 1'b0;
    #1 a = 1'b1;
    #1 $display("OBS before_delay_elapses time=%0d y=%b", $time, y);
    #5 $display("OBS after_delay_elapses time=%0d y=%b", $time, y);
    $finish;
  end
endmodule
