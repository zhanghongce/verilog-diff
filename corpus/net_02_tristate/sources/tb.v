module tb;
  reg enable;
  reg data;
  wire y;
  reg phase;

  tri_dut u_dut(.enable(enable), .data(data), .y(y));

  initial begin
    enable = 1'b0;
    data = 1'b1;
    phase = 1'b0;
    #1 $display("OBS tristate_disabled y=%b", y);
    enable = 1'b1;
    #1 $display("OBS tristate_enabled y=%b", y);
    $finish;
  end
endmodule
