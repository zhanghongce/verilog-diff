module disable_loop_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  integer i;

  always @* begin : reverse_scan
    y = 8'h00;
    for (i = 0; i < 8; i = i + 1) begin
      if (i == 4)
        disable reverse_scan;
      y[i] = a[7-i];
    end
  end
endmodule
