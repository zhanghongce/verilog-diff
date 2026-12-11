module tb;
  reg signed [7:0] amount;
  reg [7:0] left_result;
  reg [7:0] right_result;
  reg signed [7:0] signed_value;
  reg signed [7:0] arithmetic_result;

  initial begin
    amount = -8'sd1;
    signed_value = -8'sd8;
    left_result = 8'h01 << amount;
    right_result = 8'h80 >> amount;
    arithmetic_result = signed_value >>> amount;
    $display("OBS negative_left=%h", left_result);
    $display("OBS negative_right=%h", right_result);
    $display("OBS negative_ashr=%h", arithmetic_result);
    $finish;
  end
endmodule
