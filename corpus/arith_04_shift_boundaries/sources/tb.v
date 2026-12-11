module tb;
  wire [7:0] left_by_8;
  wire [7:0] left_by_9;
  wire [7:0] left_by_32;
  wire [7:0] right_by_8;
  wire [7:0] right_by_9;
  wire [7:0] arithmetic_right_by_8;
  wire [7:0] arithmetic_right_by_9;
  wire [7:0] left_by_negative;
  wire [7:0] arithmetic_right_by_negative;

  shift_boundary_dut u_dut(
    .left_by_8(left_by_8),
    .left_by_9(left_by_9),
    .left_by_32(left_by_32),
    .right_by_8(right_by_8),
    .right_by_9(right_by_9),
    .arithmetic_right_by_8(arithmetic_right_by_8),
    .arithmetic_right_by_9(arithmetic_right_by_9),
    .left_by_negative(left_by_negative),
    .arithmetic_right_by_negative(arithmetic_right_by_negative)
  );

  initial begin
    #0 begin
      $display("OBS boundaries left_by_8=%h", left_by_8);
      $display("OBS boundaries left_by_9=%h", left_by_9);
      $display("OBS boundaries left_by_32=%h", left_by_32);
      $display("OBS boundaries right_by_8=%h", right_by_8);
      $display("OBS boundaries right_by_9=%h", right_by_9);
      $display("OBS boundaries arithmetic_right_by_8=%h", arithmetic_right_by_8);
      $display("OBS boundaries arithmetic_right_by_9=%h", arithmetic_right_by_9);
      $display("OBS boundaries left_by_negative=%h", left_by_negative);
      $display("OBS boundaries arithmetic_right_by_negative=%h", arithmetic_right_by_negative);
    end
    $finish;
  end
endmodule
