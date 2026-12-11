module tb;
  wire y;

  translate_off_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS translate_off y=%b", y);
    $finish;
  end
endmodule
