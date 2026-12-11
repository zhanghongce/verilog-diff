module for_init_decl_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  always @* begin
    for (integer i = 0; i < 8; i = i + 1) begin
      y[i] = a[7-i];
    end
  end
endmodule
