module tb;
  wire [7:0] unknown_left;
  wire [7:0] unknown_right;
  wire [7:0] unknown_arithmetic_right;
  wire [7:0] unknown_add;
  wire [7:0] unknown_divide;

  unknown_arithmetic_dut u_dut(
    .unknown_left(unknown_left),
    .unknown_right(unknown_right),
    .unknown_arithmetic_right(unknown_arithmetic_right),
    .unknown_add(unknown_add),
    .unknown_divide(unknown_divide)
  );

  initial begin
    #1 begin
      $display("OBS unknown unknown_left=%h", unknown_left);
      $display("OBS unknown unknown_right=%h", unknown_right);
      $display("OBS unknown unknown_arithmetic_right=%h", unknown_arithmetic_right);
      $display("OBS unknown unknown_add=%h", unknown_add);
      $display("OBS unknown unknown_divide=%h", unknown_divide);
    end
    $finish;
  end
endmodule
