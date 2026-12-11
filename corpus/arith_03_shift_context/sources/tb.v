module tb;
  wire [15:0] context_left;
  wire [15:0] self_left;
  wire [15:0] wide_left;
  wire [15:0] context_arithmetic_right;
  wire [15:0] self_arithmetic_right;
  wire [15:0] logical_right;
  wire [15:0] signed_logical_right;
  wire [15:0] small_context_arithmetic;

  shift_context_dut u_dut(
    .context_left(context_left),
    .self_left(self_left),
    .wide_left(wide_left),
    .context_arithmetic_right(context_arithmetic_right),
    .self_arithmetic_right(self_arithmetic_right),
    .logical_right(logical_right),
    .signed_logical_right(signed_logical_right),
    .small_context_arithmetic(small_context_arithmetic)
  );

  initial begin
    #0 begin
      $display("OBS shifts context_left=%h", context_left);
      $display("OBS shifts self_left=%h", self_left);
      $display("OBS shifts wide_left=%h", wide_left);
      $display("OBS shifts context_arithmetic_right=%h", context_arithmetic_right);
      $display("OBS shifts self_arithmetic_right=%h", self_arithmetic_right);
      $display("OBS shifts logical_right=%h", logical_right);
      $display("OBS shifts signed_logical_right=%h", signed_logical_right);
      $display("OBS shifts small_context_arithmetic=%h", small_context_arithmetic);
    end
    $finish;
  end
endmodule
