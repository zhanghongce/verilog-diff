module break_continue_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  integer i;

  always @* begin
    y = 8'h00;
    for (i = 0; i < 8; i = i + 1) begin
      if (i == 1)
        continue;
      if (i == 5)
        break;
      y[i] = a[7-i];
    end
  end
endmodule
