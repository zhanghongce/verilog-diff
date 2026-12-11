module same_block_nba_dut(
  input wire clk,
  input wire [7:0] d,
  output reg [7:0] q
);
  always @(posedge clk) begin
    q <= 8'h11;
    q <= 8'h22;
    q <= d;
  end
endmodule
