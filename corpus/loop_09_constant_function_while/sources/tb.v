module tb;
  wire [7:0] y;

  constant_while_function_dut u_dut(.y(y));

  initial begin
    #0 $display("OBS while_function y=%h", y);
    $finish;
  end
endmodule
