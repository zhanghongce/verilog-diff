module tb;
  wire q;

  forever_delay_dut u_dut(.q(q));

  initial begin
    #7 $display("OBS forever_delay q=%b", q);
    $finish;
  end
endmodule
