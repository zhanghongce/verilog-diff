module tb;
  reg [7:0] a;
  wire [7:0] y;

  implicit_select_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'ha5;
    #0 $display("OBS implicit_select y=%h", y);
    $finish;
  end
endmodule
