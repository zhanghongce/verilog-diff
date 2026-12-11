module dynamic_for_dut(
  input wire [7:0] a,
  input wire [3:0] count,
  output reg [7:0] y
);
  integer i;

  always @* begin
    y = 8'h00;
    for (i = 0; i < count; i = i + 1) begin
      y[i] = a[7-i];
    end
  end
endmodule
