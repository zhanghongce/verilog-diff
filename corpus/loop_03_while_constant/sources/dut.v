module constant_while_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  integer i;

  always @* begin
    y = 8'h00;
    i = 0;
    while (i < 8) begin
      y[i] = a[7-i];
      i = i + 1;
    end
  end
endmodule
