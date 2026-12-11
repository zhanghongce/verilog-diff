module unknown_arithmetic_dut(
  output wire [7:0] unknown_left,
  output wire [7:0] unknown_right,
  output wire [7:0] unknown_arithmetic_right,
  output wire [7:0] unknown_add,
  output wire [7:0] unknown_divide
);
  reg [7:0] value;
  reg [3:0] shift_amount;
  reg [7:0] addend;
  reg [7:0] divisor;

  initial begin
    value = 8'h01;
    shift_amount = 4'bx;
    addend = 8'hx;
    divisor = 8'hx;
  end

  assign unknown_left = value << shift_amount;
  assign unknown_right = value >> shift_amount;
  assign unknown_arithmetic_right = $signed(8'h80) >>> shift_amount;
  assign unknown_add = value + addend;
  assign unknown_divide = 8'd10 / divisor;
endmodule
