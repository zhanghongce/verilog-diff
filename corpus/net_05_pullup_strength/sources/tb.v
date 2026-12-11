module tb;
  wire y;

  strength_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS strength_resolution y=%b", y);
    $finish;
  end
endmodule
