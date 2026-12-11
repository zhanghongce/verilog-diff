module tb;
  wire [7:0] y;

  wire_reg_conflict_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS wire_reg_conflict y=%h", y);
    $finish;
  end
endmodule
