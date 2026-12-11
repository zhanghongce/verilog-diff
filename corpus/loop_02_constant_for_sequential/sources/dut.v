module constant_for_seq_dut(
  input wire clk,
  input wire [7:0] d,
  output reg [7:0] q
);
  integer i;

  always @(posedge clk) begin
    for (i = 0; i < 8; i = i + 1) begin
      q[i] <= d[i];
    end
  end
endmodule
