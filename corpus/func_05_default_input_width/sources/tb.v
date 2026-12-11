module tb;
  reg [7:0] x;
  wire [7:0] y;

  default_function_arg_dut u_dut(.x(x), .y(y));

  initial begin
    x = 8'ha5;
    #0 $display("OBS default_width y=%h", y);
    $finish;
  end
endmodule
