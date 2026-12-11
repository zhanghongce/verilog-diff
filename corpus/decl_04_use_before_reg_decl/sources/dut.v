module use_before_reg_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  always @* begin
    y = temporary;
  end

  reg [7:0] temporary;

  always @* begin
    temporary = a + 8'd1;
  end
endmodule
