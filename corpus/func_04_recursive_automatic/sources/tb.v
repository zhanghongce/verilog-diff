module tb;
  reg [7:0] n;
  wire [15:0] y;

  recursive_function_dut u_dut(.n(n), .y(y));

  initial begin
    n = 8'd5;
    #0 $display("OBS factorial y=%h", y);
    $finish;
  end
endmodule
