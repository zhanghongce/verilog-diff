module output_without_reg_dut(
  input wire [7:0] a,
  output [7:0] y
);
  always @* begin
    y = a;
  end
endmodule
