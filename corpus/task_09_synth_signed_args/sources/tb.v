module tb;
  reg [7:0] x;
  wire [7:0] y;
  wire [7:0] z;

  synth_task_dut u_dut(.x(x), .y(y), .z(z));

  initial begin
    x = 8'h88;
    #0 $display("OBS synth_task signed=%h unsigned=%h", y, z);
    $finish;
  end
endmodule
