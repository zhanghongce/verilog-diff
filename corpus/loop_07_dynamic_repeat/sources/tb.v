module tb;
  reg [7:0] a;
  reg [3:0] count;
  wire [7:0] y;

  dynamic_repeat_dut u_dut(.a(a), .count(count), .y(y));

  initial begin
    a = 8'h96;
    count = 4'd5;
    #0 $display("OBS dynamic_repeat y=%h", y);
    $finish;
  end
endmodule
