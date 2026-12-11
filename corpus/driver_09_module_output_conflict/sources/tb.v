module tb;
  wire y;

  module_output_conflict_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS module_output_conflict y=%b", y);
    $finish;
  end
endmodule
