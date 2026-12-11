module tb;
  wire [7:0] y;

  implicit_port_top u_dut(.y(y));

  initial begin
    #0 $display("OBS implicit_port y=%h", y);
    $finish;
  end
endmodule
