module late_block_decl_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  always @* begin
    y = a;
    reg [7:0] temporary;
    temporary = a + 8'd1;
    y = temporary;
  end
endmodule
