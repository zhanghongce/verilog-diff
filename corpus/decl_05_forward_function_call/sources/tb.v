module tb;
  reg [7:0] a;
  wire [7:0] y;

  forward_function_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'ha5;
    #0 $display("OBS forward_function y=%h", y);
    $finish;
  end
endmodule
