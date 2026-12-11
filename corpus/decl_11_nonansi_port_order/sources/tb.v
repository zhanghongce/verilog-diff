module tb;
  reg [7:0] a;
  wire [7:0] y;

  port_order_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'ha5;
    #0 $display("OBS port_order y=%h", y);
    $finish;
  end
endmodule
