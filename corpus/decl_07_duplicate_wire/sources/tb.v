module tb;
  wire [7:0] y;

  duplicate_wire_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS duplicate y=%h", y);
    $finish;
  end
endmodule
