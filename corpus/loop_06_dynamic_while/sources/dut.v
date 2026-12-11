module dynamic_while_dut(
  input wire [7:0] a,
  input wire [3:0] count,
  output reg [7:0] y
);
  integer i;

  always @* begin
    y = 8'h00;
    i = 0;
    while (i < count) begin
      y[i] = a[7-i];
      i = i + 1;
    end
  end
endmodule
