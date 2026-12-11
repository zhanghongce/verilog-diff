module tb;
  reg [7:0] a;
  wire [7:0] y;

  procedural_inference_dut u_dut(.a(a), .y(y));

  initial begin
    a = 8'ha5;
    #0 $display("OBS procedural_lvalue y=%h", y);
    $finish;
  end
endmodule
