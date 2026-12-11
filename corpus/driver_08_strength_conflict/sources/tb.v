module tb;
  wire y;

  strength_conflict_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS strength_conflict y=%b", y);
    $finish;
  end
endmodule
